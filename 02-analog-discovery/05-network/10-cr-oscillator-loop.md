---
book: analog-discovery
chapter: 5
id: 5-10
title: CR 発振回路の帰還路をループを切って測る
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 5-10 CR 発振回路の帰還路をループを切って測る

発振回路は「ループを 1 周した信号が、元の信号とぴったり同じ (利得 1・位相 0°)
になる」ときに発振する (バルクハウゼンの条件)。CR 移相発振回路を組み、**わざと
帰還路を 1 か所で切り**、そこに Wavegen で信号を注入して、ループを 1 周した
信号がどう変わって戻ってくるかを Network で測る。中級の 5-17 (アンプの位相余裕)
と同じ「ループを切って測る」考え方を、発振回路で先に体験する。

見るのはループを 1 周した利得と位相の周波数特性なので、オシロではなくグラフにした。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/circuit/10-cr-oscillator-loop.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 CR 移相発振回路 (S1 でループを切る)
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
  G2: ground 3,3
  Rin: resistor 5,1 7,1 10k l=$\mathrm{R_{in}}$
  U1: opamp 9,3 +down
  G3: ground 8,5
  Rf: resistor 7,1 11,1 300k l=$\mathrm{R_f}$
  C1: capacitor 11,1 15,1 10n l=$\mathrm{C_1}$
  R1: resistor 15,1 15,3 10k l=$\mathrm{R_1}$
  G4: ground 15,3
  C2: capacitor 15,1 19,1 10n l=$\mathrm{C_2}$
  R2: resistor 19,1 19,3 10k l=$\mathrm{R_2}$
  G5: ground 19,3
  C3: capacitor 19,1 23,1 10n l=$\mathrm{C_3}$
  Rt: resistor 23,1 23,3 10k l=$\mathrm{R_t}$
  G7: ground 23,3
  M2: voltmeter 25,1 25,3 l=$\mathrm{CH2}$
  G6: ground 25,3
  S1: switch 5,6 7,6
wires:
  - 1,1 -- 3,1
  - 3,1 -- 5,1
  - 7,1 |- U1.-
  - U1.+ -| 8,5
  - U1.out -| 11,1
  - 23,1 -- 24,1 -- 25,1
  - 24,1 -- 24,6
  - 24,6 -- 7,6
  - 5,6 -- 5,1
spice:
  U1: vp=5 vn=-5
```

</details>

- U1 は反転増幅 (R<sub>in</sub> = 10 kΩ (キロオーム)、R<sub>f</sub> = 300 kΩ、利得 = −R<sub>f</sub>/R<sub>in</sub> = −30 倍)。
  U1.+ は GND
- C1・R1・C2・R2・C3 は**移相回路**。すべて C = 10 nF、R = 10 kΩ (R<sub>1</sub>・R<sub>2</sub>・
  R<sub>in</sub> の 3 つがこの回路網の抵抗そのもの)。理想的にはこの 3 段が、
  ある 1 つの周波数でちょうど 180° 位相を遅らせ、振幅を 1/29 に落とす
  (下の「見るべき値」の計算根拠)
- **S1 が帰還路の切れ目。** 閉じれば「U1 出力 → 移相回路 → R<sub>in</sub> → U1 入力」の
  ループが閉じて自励発振になる (この題では発振させない)。**開いて**、代わりに
  W1 (CH1 で監視) を R<sub>in</sub> 側に注入し、移相回路側の応答 (CH2) と比べる
- **R<sub>t</sub> (10 kΩ) は切り口の負荷の身代わり。** ループが閉じているとき、ノード C
  (C<sub>3</sub> の先) は R<sub>in</sub> を通して U1 の仮想接地 (0 V) へ電流を流している。
  S1 を開くとこの負荷が消え、ノード C が開放になって移相回路の振幅も位相も
  変わってしまう (649.7 Hz で ×0.11・+124° 程度になり、下の表と合わない)。そこで
  R<sub>in</sub> と同じ 10 kΩ を GND へ落として、閉じたときと同じ負荷を再現する。
  **実際に発振させるときは S1 を閉じ、R<sub>t</sub> は外す**

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/breadboard/10-cr-oscillator-loop.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: full
parts:
  U1: dip8 @ f5 LM358
  Rin: resistor h6 h10 10k
  Rf: resistor i6 i5 300k
  C1: capacitor g5 g18 10n
  R1: resistor i18 i21 10k
  C2: capacitor h18 h28 10n
  R2: resistor i28 i31 10k
  C3: capacitor g28 g38 10n
  Rt: resistor h38 h41 10k
  S1: switch f10 f38
  AD:
    type: device
    at: bottom
    label: Analog Discovery
    pins: [V+, V-, W1, 1+, GND, 1-, 2-, 2+]
wires:
  - -b1 -- -t1 black
  - +b2 -- +t2 red
  - +t5 -- a5 red
  - a6 -- a7 green
  - a8 -- -t8 black
  - j7 -- -b7 black
  - i10 -- i12 yellow
  - j21 -- -b21 black
  - j31 -- -b31 black
  - j41 -- -b41 black
  - AD.V+ -- +b6 red
  - AD.V- -- j8 purple
  - AD.W1 -- j10 yellow
  - AD.1+ -- j12 orange
  - AD.GND -- -b14 black
  - AD.1- -- -b16 black
  - AD.2- -- -b18 black
  - AD.2+ -- j38 blue
```

</details>

- U1 (LM358) は 5-6 と同じ 1 回路目だけを使う配置。1=OUT1 (f5) が R<sub>f</sub> の
  帰還点、2=IN1− (f6) に R<sub>in</sub>・R<sub>f</sub>、3=IN1+ (f7) は GND へ。**使わない側**は
  5-6 と同じくフォロワにして固定 (`a6--a7`、`a8--(-t8)`)
- AD は下の帯に置いた (つなぐ先のほとんどが下のブロックにあるため)。V+ は下の + レールから
  2 列目の赤線 (`+b2--(+t2)`) で上の + レールへ渡し、8 番 (`a5`) に入れる
- IN1+ (j7)・R<sub>1</sub>・R<sub>2</sub>・R<sub>t</sub> の GND と AD の GND・1−・2− は**下の − レール**に落とす。
  上の − レール (5 番の GND) は 1 列目の黒線 (`-t1--(-b1)`) で下の − レールとつなぐ。
  これが無いと使わない側の 5 番が GND から浮いてしまう
- R<sub>in</sub> (6〜10 列) の 10 列側が X (W1 の注入点・CH1・S1)。**R<sub>f</sub> (5〜6 列) は
  IN1− と OUT1 を結ぶ**帰還抵抗。ここまでは 5-6 と同じ考え方。X には W1 と CH1 の 2 本を
  挿すので、黄の短い線 (`i10--i12`) で 12 列へ延ばして CH1 (1+) をそちらに挿す
- 移相回路は右へ間隔を空けて 1 段ずつ並べる: C1 (5〜18 列) → ノード A
  (18 列、R1 と C2 がここから分岐) → R1 (18〜21 列、21 列で下レールへ) →
  C2 (18〜28 列) → ノード B (28 列、R2 と C3 がここから分岐) → R2 (28〜31 列、
  31 列で下レールへ) → C3 (28〜38 列) → ノード C (38 列)。**同じ列なら
  行が違ってもつながる**ので、分岐に配線は要らない
- S1 (10〜38 列、f 行) が帰還路の切れ目。X (10 列) とノード C (38 列) を直接結ぶ
  1 本。**開いた状態で測定する** (閉じれば自励発振になる)
- R<sub>t</sub> (38〜41 列、41 列で下レールへ) がノード C の負荷の身代わり
  (S1 を閉じて発振させるときは抜く)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V、V− = −5 V。Master Enable を入れる |
| Wavegen | W1: Sine、Amplitude 30 mV (周波数は Network が掃引する) |
| Network | Start 300 Hz、Stop 1 kHz、Log、Steps 101、Reference: Channel 1。**S1 を開けたまま**掃引する |

## 見るべき値

計算値。移相回路 (C = 10 nF、R = 10 kΩ、3 段。3 段目の R は R<sub>in</sub>、測定中は
その身代わりの R<sub>t</sub>) の伝達関数を
回路方程式から求めると、**f₀ = 1/(2πRC√6 (π はパイ)) ≈ 649.7 Hz で位相がちょうど 180°
遅れ、振幅は 1/29 になる**(教科書でよく見る CR 移相発振回路の条件そのもの)。
アンプの利得は −30 倍 (R<sub>f</sub>/R<sub>in</sub> = 30)。

| 周波数 | 移相回路単体 (振幅・位相) | ループ利得 (アンプ×移相回路) |
| --- | --- | --- |
| 300 Hz | ×0.0055 (−45.2 dB)、−139.9° | −15.7 dB、+40.1° |
| 500 Hz | ×0.0195 (−34.2 dB)、−165.2° | −4.7 dB、+14.8° |
| **649.7 Hz (f₀)** | **×0.0345 (1/29)、−180.0°** | **+0.29 dB、0.0°** |
| 800 Hz | ×0.0520 (−25.7 dB)、+167.8° | +3.9 dB、−12.2° |
| 1 kHz | ×0.0775 (−22.2 dB)、+154.7° | +7.3 dB、−25.3° |

図3 は S1 を開いて測るループ利得 (−30 倍 × 移相回路) と、移相回路単体の利得。
単体の位相は ±180° で折り返して線が跳ぶので、位相はループ利得だけを描いた。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/graph/10-cr-oscillator-loop.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図3 649.7 Hz でループ利得が 0 dB (+0.29 dB) を、位相が 0° を同時に跨ぐ
x: 周波数 Hz log 300..1k
y:
  - 利得 dB -50..10
  - 位相 deg -30..45
lines:
  ループ利得 dB: 20*log10(30*(x/1591.5)^3/sqrt((1-6*(x/1591.5)^2)^2+(5*x/1591.5-(x/1591.5)^3)^2))
  移相回路単体 利得 dB: 20*log10((x/1591.5)^3/sqrt((1-6*(x/1591.5)^2)^2+(5*x/1591.5-(x/1591.5)^3)^2))
  ループ利得の位相 deg: 90-deg(atan2(5*x/1591.5-(x/1591.5)^3, 1-6*(x/1591.5)^2))
notes:
  - level 0dB
  - level 0deg
  - mark 500
  - mark 649.7
  - mark 800
```

</details>

分かること:

- **f₀ = 649.7 Hz でループ利得の位相が 0° を跨ぎ、利得は 0 dB をわずかに超える (+0.29 dB)。** CH2/CH1 の比の
  利得が 0 dB を跨ぎ、位相が 0° (360° の倍数) を跨ぐ、その**同じ周波数**である
  ことが、この回路が f₀ で発振する条件そのもの
- **R<sub>f</sub> = 300 kΩ (R<sub>in</sub> の 30 倍) にしたのは、必要な 29 倍にわずかな余裕
  (30/29 ≈ 1.03 倍、+0.29 dB) を持たせるため。** ちょうど 29 倍だとループ利得が
  厳密に 1 で、部品の誤差や温度で発振が止まりかねない。**実際に発振させるには
  1 よりわずかに大きく**しておき、振幅は最終的にアンプの飽和で頭打ちになる
  (この題では S1 を開けたままなので発振はしない)
- **移相回路単体では、f₀ でちょうど 1/29 に減衰し 180° 遅れる。** アンプの
  −180° (反転) と合わせて 1 周で 360° (= 0°) になる — CR 移相発振回路の
  「3 段の CR で 180°」という定石の中身がこの数値

## LTspice での確かめ

`sim/10-cr-oscillator-loop.cir` で図1 を解いた。オペアンプは利得 10<sup>6</sup> の理想の反転増幅 (R<sub>in</sub> 10 kΩ・R<sub>f</sub> 300 kΩ)、移相回路は C 10 nF・R 10 kΩ の 3 段で最後の R は R<sub>t</sub>。S1 を開いたループ利得 (CH2 / CH1) を読んだ。

<details><summary>結果の表</summary>

| 周波数 | 本文の数字 (ループ利得、位相) | LTspice | 判定 |
| --- | --- | --- | --- |
| 300 Hz | −15.7 dB、+40.1° | −15.69 dB、+40.06° | 合う |
| 500 Hz | −4.7 dB、+14.8° | −4.67 dB、+14.83° | 合う |
| 649.7 Hz (f₀) | +0.29 dB、0.0° | +0.293 dB、+0.004° | 合う |
| 800 Hz | +3.9 dB、−12.2° | +3.87 dB、−12.20° | 合う |
| 1 kHz | +7.3 dB、−25.3° | +7.33 dB、−25.32° | 合う |
| 位相が 0° を跨ぐ周波数 | 649.7 Hz | 649.7 Hz (+0.29 dB) | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Network の節)。CR 移相発振回路の f₀ = 1/(2πRC√6)・振幅 1/29 は、教科書でよく
使われる回路方程式による導出 (自分で確かめた)。
