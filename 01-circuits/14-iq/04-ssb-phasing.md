---
book: circuits
chapter: 14
id: 14-4
title: SSB を作る — 位相法の送信側
tier: 200
board: BB
source: 自作
era: 古
---

# 14-4 SSB を作る — 位相法の送信側

9-7 の **AM** は、搬送波 f<sub>c</sub> の両脇に、音声 f<sub>a</sub> の分だけ離れた**上側波 (f<sub>c</sub> + f<sub>a</sub>) と下側波 (f<sub>c</sub> − f<sub>a</sub>)** が立つ。
音声の中身は 2 つの側波のどちらにも同じだけ入っていて、搬送波には何も入っていない。
**SSB (単側波帯)** は、片方の側波だけを送る変調だ。占める幅は AM の半分で、電力を中身の無い搬送波に使わない。

片方の側波を消す方法は 2 つある。急な傾きのフィルタで切る**フィルタ法**と、90° ずらした 2 組の掛け算を足して打ち消す**位相法**だ。
位相法は 1920 年代に R. V. L. Hartley が特許にした古典で、14-3 (受信のイメージ除去) と同じ考えを送信に使う。
14-2 の SA612 ×2 と RC-CR の網で位相法の SSB 変調器を組み、Analog Discovery 3 (AD3) のスペクトルで**片側だけが立つ**ことを確かめる。

**なぜ消えるか (三角関数で確かめる)。** LO の網 (14-1 の 680 Ω (オーム)・470 pF) は W1 を **+45° (高域側)** と **−45° (低域側)** に分け、
音声の網 (1.6 kΩ・100 nF) は W2 を同じく +45° と −45° に分ける。U1 と U2 は次の組で掛ける (振幅は省く)。

| ミキサー | LO | 音声 | 積 = ½{和 + 差} |
| --- | --- | --- | --- |
| U1 | 高域側 cos(ω<sub>0</sub>t (ω はオメガ) + 45°) | 低域側 cos(ω<sub>a</sub>t − 45°) | ½{cos(ω<sub>0</sub> + ω<sub>a</sub>)t + cos((ω<sub>0</sub> − ω<sub>a</sub>)t + 90°)} |
| U2 | 低域側 cos(ω<sub>0</sub>t − 45°) | 高域側 cos(ω<sub>a</sub>t + 45°) | ½{cos(ω<sub>0</sub> + ω<sub>a</sub>)t + cos((ω<sub>0</sub> − ω<sub>a</sub>)t − 90°)} |

- 和の周波数 (上側波) は 2 つとも位相 0° なので、**足すとそのまま残る**
- 差の周波数 (下側波) は +90° と −90° で向きが逆なので、**足すと消える**
- LO 498 kHz・音声 995 Hz なら、**499 kHz (上側波) だけが立ち、497 kHz (下側波) は消える**
- 組を入れ替える (U1 を LO の高域側 × 音声の高域側、U2 を低域側 × 低域側) と、今度は**下側波 497 kHz が残る**。
  実物では、音声の網の 2 本の出口 (C7 と C8 の入口) を入れ替える

**網の働きを決める数。** RC-CR の網は**どの周波数でも位相差が 90°** で、振幅がそろうのは f<sub>c</sub> = 1/(2πRC (π はパイ)) だけ (14-1)。
LO の網は f<sub>c</sub> = 1/(2π · 680 Ω · 470 pF) = 497.9 kHz で、LO の 498 kHz は動かさないのでこれでよい。
音声の網は f<sub>c</sub> = 1/(2π · 1.6 kΩ · 100 nF) = 994.7 Hz なので、**W2 を 995 Hz の 1 音に決める**。

- 音声の網の出口には SA612 の入力 (約 1.5 kΩ、データシートの代表値) が 1 µF (マイクロファラド) を通してつながる。
  負荷が 2 本とも同じなので、**位相差は 90° のまま、振幅もそろったまま**で、大きさだけが 0.707 から **0.428** に下がる (計算値)
- W2 を振幅 20 mV (40 mVpp) にすると、各 SA612 の PIN 1 は 20 mV × 0.428 × 0.994 (1 µF と 1.5 kΩ の分圧) = **8.5 mV (17 mVpp)**。
  9-12・14-2 の RF (10 mV、20 mVpp) と同じくらいで、SA612 は飽和しない
- 音の高さを変えると、位相差は 90° のままだが振幅の比がずれ、下側波が消え残る (下の表、計算値)。
  実用の位相法の送信機は、300〜3000 Hz の全体で 90° を保つ**オールパスの網** (振幅は平らで位相だけを回す網) を使う。
  この題の網は 1 音でしか働かない

| W2 の周波数 | 低域側 : 高域側 (網の出口、負荷込み) | 下側波の抑圧 (網だけの計算値) |
| --- | --- | --- |
| 500 Hz | 0.466 : 0.234 | 9.6 dB |
| 900 Hz | 0.436 : 0.394 | 26.0 dB |
| 995 Hz | 0.428 : 0.428 | 理想の部品で 70 dB 以上 |
| 1100 Hz | 0.419 : 0.464 | 26.0 dB |
| 2000 Hz | 0.342 : 0.688 | 9.5 dB |

**実物でどこまで消えるか。** 実物は網の R と C のずれと、2 つの SA612 の利得の差で消え残る。
網の R・C を一様にずらした 2 万回の計算 (LO の網と音声の網の両方) では、次のようになった。

| 部品の許容差 | 抑圧の中央値 | 悪いほうから 1 割の値 |
| --- | --- | --- |
| ±1 % | 47 dB | 42 dB |
| ±5 % | 33 dB | 28 dB |
| ±10 % | 27 dB | 22 dB |

- 2 つの SA612 の利得が 5 % 違うだけでも、抑圧は 32 dB で頭打ちになる (位相が 3° ずれても同じく 32 dB)。
  14-3 の受信側と同じで、**±5 % の部品なら 25〜35 dB を見込む**
- もっと深く消したいときは、R6 を 3.9 kΩ + 半固定抵抗 2 kΩ に替えて、2 つの出力の大きさを合わせる (14-3 の半固定と同じ役目)
- **搬送波 (498 kHz)** は、理想の掛け算なら出ない。実物は SA612 の平衡のずれで LO が漏れ、その大きさは個体と配線で決まる。
  この題の図は、各 SA612 の PIN 5 に 4 mV<sub>p</sub> 漏れるとして描いた (目安)

**受信と送信は同じ箱。** この題は 14-3 の受信機 (片側のイメージを消す) の信号の向きを逆にして、片側の側波を消す送信機にした。
どちらも 90° ずれた 2 組の掛け算を足して片側を打ち消す、同じ式でできている。

> **アンテナはつながない。** 499 kHz は中波の放送の帯のすぐ下で、アンテナから出すと近くの受信を妨げうる。
> 9-16 と同じく、出力は AD3 のスコープにケーブルで直につなぐだけにする。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/14-iq/circuit/04-ssb-phasing.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 位相法の SSB 変調器 (W1 が LO、W2 が音声)
parts:
  W2: sine 1,8 1,10 l=$\mathrm{W2}$
  G4: ground 1,10
  R3: resistor 3,8 4,8 1.6k
  C5: capacitor 5,8 5,9 100n
  G5: ground 5,9
  C7: capacitor 7,8 8,8 1u
  C6: capacitor 3,19 4,19 100n
  R4: resistor 5,19 5,20 1.6k
  G6: ground 5,20
  C8: capacitor 7,19 8,19 1u
  U1: ic 16,10 SA612
  VCC: vcc 16,7 5V
  G8: ground 16,13
  C9: capacitor 11,11 11,12 1u
  G7: ground 11,12
  U2: ic 16,21 SA612
  VCC: vcc 16,18 5V
  G10: ground 16,24
  C10: capacitor 11,22 11,23 1u
  G9: ground 11,23
  W1: sine 5,14 5,16 l=$\mathrm{W1}$
  G1: ground 5,16
  C2: capacitor 8,14 9,14 470p
  R2: resistor 10,14 10,15 680
  G3: ground 10,15
  C3: capacitor 12,14 13,14 10n
  R1: resistor 7,14 7,16 680
  C1: capacitor 7,16 7,17 470p
  G2: ground 7,17
  C4: capacitor 9,20 9,21 10n
  R5: resistor 20,13 20,15 4.7k
  R6: resistor 20,17 20,19 4.7k
  C13: capacitor 22,16 23,16 100n
  M1: voltmeter 25,16 25,18 l=$\mathrm{CH1}$
  G11: ground 25,18
  VCC: vcc 23,21 5V
  C11: capacitor 23,21 23,23 100n
  G12: ground 23,23
  C12: capacitor 26,21 26,23 100n
  G13: ground 26,23
wires:
  - 1,8 -- 2,8
  - 2,8 -- 3,8
  - 2,8 -- 2,19
  - 4,8 -- 5,8
  - 5,8 -- 7,8
  - 8,8 -- 13,8
  - U1.IN_A -| 13,8
  - 2,19 -- 3,19
  - 4,19 -- 5,19
  - 5,19 -- 7,19
  - 8,19 -- 13,19
  - U2.IN_A -| 13,19
  - U1.IN_B -| 11,11
  - U2.IN_B -| 11,22
  - U1.GND |- 16,13
  - U2.GND |- 16,24
  - U1.VCC |- 16,7
  - U2.VCC |- 16,18
  - 5,14 -- 7,14
  - 7,14 -- 8,14
  - 9,14 -- 10,14
  - 10,14 -- 12,14
  - U1.OSC_B -| 13,14
  - 7,16 -- 9,16
  - 9,16 -- 9,20
  - 9,21 -- 9,25
  - 9,25 -- 13,25
  - U2.OSC_B -| 13,25
  - U1.OUT_B -| 20,13
  - 20,15 -- 20,16
  - 20,16 -- 20,17
  - U2.OUT_B -| 20,19
  - 20,16 -- 22,16
  - 23,16 -- 25,16
  - 23,21 -- 26,21
notes:
  - text 10,13 small center: LO +45°
  - text 8.5,15.5 small center: LO -45°
  - text 5,7 small center: 音声 -45°
  - text 5,18 small center: 音声 +45°
  - text 19,16 small center: 和の点
style:
  pitch: 1
```

</details>

- **LO (W1)** は振幅 0.25 V (0.5 Vpp)。LO の網の 2 本の出口は約 0.35 Vpp ずつで、
  SA612 の外部 LO の要求 (200 mVpp 以上) を満たす (14-2 と同じ)。C3・C4 (10 nF) で直流を切って PIN 6 へ入れる
- **音声 (W2)** は振幅 20 mV (40 mVpp)。音声の網の低域側 (R3 → C5) が −45°、高域側 (C6 → R4) が +45°。
  C7・C8 (1 µF) で直流を切って PIN 1 へ入れる。PIN 2 は C9・C10 (1 µF) で交流だけ GND に落とす。
  9-12 の 10 nF では 995 Hz に対して 16 kΩ もあり、交流の GND にならないので 1 µF にした
- **出力は PIN 5 (OUT_B)** を使う。PIN 4 (OUT_A) とは逆相なので、
  2 つとも PIN 5 にそろえれば和は変わらない (側波がそろって反転するだけ)。PIN 4 と PIN 7 はつながない
- **和は受け身の抵抗で取る**。R5・R6 (4.7 kΩ) で 2 つの PIN 5 を 1 点に集める。各出力は内部の 1.5 kΩ を通して出るので、
  和の点は 2 つの出力の**平均** (½ の和) になる。MCP6002 などの OP アンプの加算器は GBW が約 1 MHz で、500 kHz を足せない
- C13 (100 nF) で直流 (約 4 V) を切って CH1 へ。AD3 のスコープは入力が約 1 MΩ で、和の点をほとんど引っ張らない
- C11・C12 は U1・U2 の電源のパスコン。+5 V は AD3 の V+ (Supplies で 5 V)
- 図1 は 14-2 と同じ並び (音声は IC の上から、LO は下から入れ、和は右)。
  交差は 1 か所 (U2 へ行く LO と音声の線) で、黒丸は無くつながっていない

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/14-iq/breadboard/04-ssb-phasing.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 ブレッドボードに組む (LO の網は左上、音声の網は左下、和は右)
board: full
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, W2, W1, 1+, 1-]
  R1: resistor b6 b13 680
  C1: capacitor/ceramic a13 -t13 470p
  C2: capacitor/ceramic d6 d10 470p
  R2: resistor a10 -t10 680
  C3: capacitor/ceramic b19 b24 10n
  U1: dip8 @ e22 SA612
  C11: capacitor/ceramic +t20 -t20 100n
  R5: resistor a25 a30 4k7
  C4: capacitor/ceramic c34 c42 10n
  U2: dip8 @ e40 SA612
  C12: capacitor/ceramic +t38 -t38 100n
  R6: resistor c43 c48 4k7
  C13: capacitor/ceramic d48 d53 100n
  R3: resistor g3 g13 1k6
  C6: capacitor/film i3 i8 100n
  R4: resistor j8 -b8 1k6
  C5: capacitor/film j13 -b13 100n
  C7: capacitor/film h18 h22 1u
  C9: capacitor/film h23 h27 1u
  C8: capacitor/film i37 i40 1u
  C10: capacitor/film h41 h45 1u
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.W2 -- a3 yellow
  - e3 -- f3 yellow
  - AD.W1 -- a6 green
  - e10 -- e19 green
  - d13 -- d34 white
  - a22 -- +t22 red
  - a40 -- +t40 red
  - b30 -- b48 orange
  - AD.1+ -- a53 orange
  - AD.1- -- -t55 black
  - f8 -- f19 purple
  - g19 -- g37 purple
  - i13 -- i18 blue
  - j24 -- -b24 black
  - j27 -- -b27 black
  - j42 -- -b42 black
  - j45 -- -b45 black
  - -t62 -- -b62 black
```

</details>

- 回路は 498 kHz までで、ブレッドボードの 3 MHz 以下に収まる。LO の網の 470 pF は小さいので、リードを短く切って挿す
- **電源**: AD3 の V+ (赤) を上の + レールへ、GND (黒) を上の − レールへ。上下の − レールは 62 列で渡す。
  U1 の PIN 8 (22 列) と U2 の PIN 8 (40 列) から + レールへ赤い線。C11 (20 列) と C12 (38 列) は + と − のレールの間に直に挿す
- **LO の網 (左上)**: W1 (緑) を a6 へ。R1 (b6〜b13) と C1 (a13 から − レール) が低域側で、13 列が LO の −45°。
  C2 (d6〜d10) と R2 (a10 から − レール) が高域側で、10 列が LO の +45°
  - +45° は e10〜e19 の緑の線から C3 (b19〜b24) を通して U1 の PIN 6 (24 列) へ
  - −45° は d13〜d34 の白い線から C4 (c34〜c42) を通して U2 の PIN 6 (42 列) へ
- **音声の網 (左下)**: W2 (黄) を a3 へ挿し、e3〜f3 の黄の線で下の段の 3 列へ。R3 (g3〜g13) と C5 (j13 から − レール) が低域側で、
  13 列が音声の −45°。C6 (i3〜i8) と R4 (j8 から − レール) が高域側で、8 列が音声の +45°
  - −45° は i13〜i18 の青い線から C7 (h18〜h22) を通して U1 の PIN 1 (22 列) へ
  - +45° は f8〜f19 と g19〜g37 の紫の線から C8 (i37〜i40) を通して U2 の PIN 1 (40 列) へ
- **SA612**: U1 は 22〜25 列、U2 は 40〜43 列で溝をまたぐ (切り欠きを左、PIN 1 は左下)。PIN 2 は C9・C10 (h 行) から 27 列・45 列の黒い線で − レールへ、
  PIN 3 は 24 列・42 列の黒い線で − レールへ
- **和**: U1 の PIN 5 (25 列) から R5 (a25〜a30) と b30〜b48 の橙の線で 48 列へ。U2 の PIN 5 (43 列) から R6 (c43〜c48) で 48 列へ。
  48 列が和の点。C13 (d48〜d53) を通して CH1 の 1+ (橙) を a53 に挿し、1− (黒) は − レールへ

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| U1・U2 | ダブルバランスドミキサー IC | SA612A (NE612A)、DIP8 |
| R1・R2 | 抵抗 (LO の網) | 680 Ω (±1 % の金属皮膜にすると抑圧が深くなる) |
| C1・C2 | セラミックコンデンサ (LO の網、NP0/C0G) | 470 pF (471) |
| R3・R4 | 抵抗 (音声の網) | 1.6 kΩ (E24) |
| C5・C6 | フィルムコンデンサ (音声の網) | 100 nF (104) |
| C3・C4 | セラミックコンデンサ (LO の結合) | 10 nF (103) |
| C7・C8 | フィルムコンデンサ (音声の結合) | 1 µF (105) |
| C9・C10 | フィルムコンデンサ (PIN 2 を交流で GND へ) | 1 µF (105) |
| C11・C12 | セラミックコンデンサ (電源のパスコン) | 100 nF (104) |
| R5・R6 | 抵抗 (和を取る) | 4.7 kΩ |
| C13 | セラミックコンデンサ (直流を切る) | 100 nF (104) |
| — | 信号源・計器・電源 | Analog Discovery 3 (W1・W2、Scope、Spectrum、V+ 5 V) |

- 網の 2 本の枝は、テスターで R を測って近い 2 本を組にするだけでも抑圧が深くなる

## 計器の設定

Analog Discovery 3 だけを使う。LO と音声を W1・W2 で作り、498 kHz の両脇 1 kHz の線を Spectrum (FFT) で分けて見る。
同じ和の点を Scope でも見て、側波が 1 本 (SSB) か 2 本 (両側波帯) かを包絡線の形で比べる。

| 項目 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V (V− は使わない) |
| Wavegen W1 (LO) | Sine、498 kHz、振幅 0.25 V (0.5 Vpp)、オフセット 0 V |
| Wavegen W2 (音声) | Sine、995 Hz、振幅 20 mV (40 mVpp)、オフセット 0 V |
| Scope | CH1 = 1+ を C13 の先、1− を GND。50 mV/div、200 µs/div、トリガは CH1 の立ち上がり 0 V。標本化は 5 MS/s 以上 (499 kHz を折り返さない) |
| Spectrum | 開始 490 kHz・終了 506 kHz、FFT 32768 点、窓は Flat Top、縦軸 dBm (50 Ω)、REF 3 dBm。チャンネルは CH1 |

- 標本化は 506 kHz × 2.56 ≈ 1.30 MHz、分解能は 1.30 MHz ÷ 32768 ≈ **39.5 Hz**。1 kHz 離れた 497・498・499 kHz の線がはっきり分かれる。
  9-12 の設定 (0〜2.5 MHz、8192 点、分解能 0.78 kHz) では、1 kHz 隣の線が Flat Top の幅に埋もれて分かれない
- 比べるため、**R6 を抜いて U1 だけ**にした画面も撮る (図4・図6)。U1 だけなら両側波帯 (搬送波を抑えた AM) になる

## 計器の画面

目安。各 SA612 の変換利得を 9-12 と同じ 17 dB (7.08 倍、片側の出力・1 側波あたり) と見ると、PIN 5 の各側波は
8.5 mV × 7.08 = 60.3 mV<sub>p</sub>。和の点は 2 つの平均なので、上側波は **60.3 mV<sub>p</sub> = −14.4 dBm** のまま残る (rms で表す)。
大きさは実物で変わるが、**上側波と下側波の比 (抑圧) は網と利得のそろい方で決まる** (上の表)。図3 は ±5 % の部品の中央値 33 dB で描いた。

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/14-iq/spectrum/04-ssb-phasing-1.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図3 SSB (U1 + U2) — 上側波 498.995 kHz だけが立ち、下側波は 33 dB 下
device: ad3
sweep: 490k-506k
samples: 32768
window: flattop
unit: dBm
ref: 3dBm
signal:
  - sine 498.995kHz 60.3mV
  - sine 497.005kHz 1.35mV
  - sine 498kHz 2.83mV
markers: [498.995k, 497.005k, 498k]
```

</details>

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/14-iq/spectrum/04-ssb-phasing-2.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図4 R6 を抜いて U1 だけ — 両側波帯 (搬送波を抑えた AM)、図3 と同じ尺度
device: ad3
sweep: 490k-506k
samples: 32768
window: flattop
unit: dBm
ref: 3dBm
signal:
  - sine 498.995kHz 60.3mV
  - sine 497.005kHz 60.3mV
  - sine 498kHz 4mV
markers: [498.995k, 497.005k, 498k]
```

</details>

- マーカーは FFT の分解能 39.5 Hz の刻みに吸い付くので、読み値の周波数は 499.003 kHz のように少しずれる
- 図3 のマーカー 1 が上側波 (498 kHz + 995 Hz = 498.995 kHz)、2 が下側波 (497.005 kHz)、3 が搬送波の漏れ (498 kHz)
- 図4 は U1 だけなので、上側波と下側波が同じ高さで立つ。9-7 の AM から搬送波を抜いた形で、**両側波帯 (DSB)** と呼ぶ。
  図3 と比べると、**U2 を足しただけで下側波が 33 dB 下がり、上側波は同じ高さのまま**なのが分かる
- 搬送波 (マーカー 3) は、U1 だけで 4 mV (目安)。2 つを足すと、2 つの漏れは LO の網で 90° ずれているので 0.707 倍の 2.83 mV になる

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/14-iq/scope/04-ssb-phasing-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図5 SSB (U1 + U2) — 包絡線は平ら (1 本の正弦)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: = 60.3mV * sin(2 * pi * 498.995kHz * t) + 1.35mV * sin(2 * pi * 497.005kHz * t) + 2.83mV * sin(2 * pi * 498kHz * t), range: 50mV/div}
measure: [vpp, freq]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/14-iq/scope/04-ssb-phasing-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図6 R6 を抜いて U1 だけ — 包絡線が 995 Hz の 2 倍で膨らんでは 0 になる (図5 と同じ尺度)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: = 120.6mV * cos(2 * pi * 995Hz * t) * sin(2 * pi * 498kHz * t) + 4mV * sin(2 * pi * 498kHz * t), range: 50mV/div}
cursors: [-251.3us, 251.3us]
measure: [vpp]
```

</details>

- 図5 は 498.995 kHz の 1 本の正弦なので、2 ms の画面では一様な帯に見える。幅は約 2 × 60 mV。
  下側波と搬送波の残り (−33 dB・−27 dB) が、帯の縁をわずかに揺らす
- 図6 は 2 つの側波の和 = 120.6 mV × cos(2π · 995 Hz · t) × sin(2π · 498 kHz · t)。包絡線は |cos| の形で、
  **502.5 µs (1/(2 × 995 Hz)) ごとに 0 に近づく**。カーソルはその 2 つの谷 (−251.3 µs と +251.3 µs)
- 1 音の SSB は、LO から 995 Hz ずれた周波数の正弦そのものだ

## 見るべき値

計算値。大きさは 9-12 の変換利得 (17 dB) からの目安、抑圧の dB は網の計算 (上の表) による。

| 確かめること | 期待する値 |
| --- | --- |
| 各 SA612 の PIN 1 の音声 | 8.5 mV (17 mVpp)。網の出口は負荷込みで 0.428 倍 |
| 各 SA612 の PIN 6 の LO | 約 0.35 Vpp (200 mVpp 以上) |
| 図3 の上側波 (マーカー 1) | 499.003 kHz で −14.39 dBm (目安。60.3 mV<sub>p</sub>) |
| 図3 の下側波 (マーカー 2) | 496.987 kHz で −47.40 dBm。上側波より 33 dB 下 (±5 % の部品の中央値。25〜35 dB を見込む) |
| 図3 の搬送波 (マーカー 3) | 498.015 kHz で −40.96 dBm (目安。SA612 の平衡で決まる) |
| 図4 (U1 だけ) の上側波・下側波 | −14.39 dBm と −14.40 dBm。同じ高さ (両側波帯)。搬送波は −37.96 dBm (目安) |
| 図5 の CH1 | 129 mVpp・499.0 kHz。包絡線は平ら |
| 図6 の包絡線の谷の間隔 | ΔX (Δ はデルタ) = 502.6 µs (1/ΔX = 1.990 kHz = 音の 2 倍) |
| 音声の網の出口を入れ替える | 497.005 kHz が残り、498.995 kHz が 33 dB ほど下がる |
| W2 を 2 kHz にする | 下側波の抑圧が 9.5 dB に落ちる (網の振幅がそろわない)。位相差は 90° のまま |
| W1 を止める | 側波が消える (掛ける相手が無い) |

## LTspice での確かめ

デッキは `sim/04-ssb-phasing.cir` (過渡解析。LO の網・音声の網・SA612・R5 と R6 の和まで回路図どおり)。
**SA612 は掛け算のモデルで、実測ではない仮定**: PIN 5 の各側波の peak を 7.08 × (PIN 1 の音声 peak) (9-12 の変換利得 17 dB の目安)、入力・出力とも 1.5 kΩ、PIN 6 の入力は 10 kΩ と置いた。
搬送波の漏れはモデルに入れていない (理想の掛け算)。

<details><summary>結果の表</summary>

| 確かめること | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 各 SA612 の PIN 1 の音声 (995 Hz) | 8.5 mV<sub>p</sub> (0.428 倍) | 8.51 mV・8.51 mV | 合う |
| 下側波の抑圧 500 Hz | 9.6 dB | 9.6 dB | 合う |
| 下側波の抑圧 900 Hz | 26.0 dB | 26.0 dB | 合う |
| 下側波の抑圧 995 Hz | 理想の部品で 70 dB 以上 | 80 dB (LTspice の数値の底) | 合う |
| 下側波の抑圧 1100 Hz | 26.0 dB | 26.0 dB | 合う |
| 下側波の抑圧 2000 Hz | 9.5 dB | 9.5 dB | 合う |
| 2000 Hz の網の出口 (低域側 : 高域側) | 0.342 : 0.688 (÷ 20 mV) | 6.84 mV : 13.75 mV (÷ 20 mV = 0.342 : 0.687) | 合う |
| 上側波 (995 Hz) | 60.3 mV<sub>p</sub> (−14.4 dBm、目安) | 58.0 mV<sub>p</sub> (−14.7 dBm) | 目安の範囲 (下記) |

</details>

- 上側波の差 (60.3 → 58.0 mV、4 %) は、LTspice が LO の網の出口に PIN 6 の 10 kΩ の負荷 (0.707 → 0.683 倍) を含むため。PIN 6 の入力抵抗は実物で確かめていないので、図の数字は目安のまま直していない
- 500 Hz の網の出口 (0.466 : 0.234) は、本文の表では 1 µF の結合の分 (500 Hz で 0.978 倍) を含めていない。LTspice は結合込みで 9.12 mV : 4.59 mV (÷ 20 mV = 0.456 : 0.229)。抑圧の 9.6 dB は結合込みでも同じ
- 2 万回の計算の表 (±1 % で 47 dB など) は Python の計算で、LTspice では回していない

## 出典

自作。SA612A のピンの並び (PIN 1・2 = RF 入力、3 = GND、4・5 = 出力、6・7 = 発振、8 = VCC)、入力と出力の抵抗 1.5 kΩ、
変換利得 (代表 17 dB)、外部 LO の 200 mVpp 以上は NXP の SA612A データシートと応用ノート AN1983 による。
位相法 (phasing method) の SSB は R. V. L. Hartley の特許 ([US 1,666,206](https://patents.google.com/patent/US1666206A/en)、1920 年代) による古典の方式。
抑圧の dB は、網の伝達関数 (SA612 の入力 1.5 kΩ を負荷に含む) と、R・C を一様にずらした 2 万回の計算 (Python) による計算値。
