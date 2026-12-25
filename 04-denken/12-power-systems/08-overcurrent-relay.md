---
book: denken
chapter: 12
id: 12-8
title: 過電流継電器 — 設定を超えると遮断する (比較器 + リレー)
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 12-8 過電流継電器 — 設定を超えると遮断する (比較器 + リレー)

配電線や設備に事故 (短絡・過負荷) が起きて電流が増えたら、**過電流継電器 (OCR)** がそれを見つけて遮断器を
開く。OCR は電流が**整定値 (動作電流)** を超えたら動くが、すぐには動かず、**電流が大きいほど早く動く
(反限時特性)**。こうしておくと、事故点に近い継電器が先に動き、手前の継電器はその間待つ (保護協調)。
ここでは 5 V の直流で、シャント抵抗で電流を電圧にし、RC で遅らせてから比較器で整定値と比べ、リレーで
負荷を切り離す。リレーは自分の接点で自分を保持し、リセットのボタンを押すまで切ったままにする
(遮断器が開いたままになるのと同じ)。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| Vs = Rs × I | シャント Rs (10 Ω (オーム)) が電流を電圧にする |
| Vref = 5 V × R2 / (R1 + R2) = 0.2 V | 整定値。Vs が 0.2 V、つまり I = 20 mA で動く |
| v_T(t) = Vf + (V0 − Vf) e^(−t/τ)、τ = Rf Cf | 事故の後、比較器の入力 T は τ (タウ) = 1 s で Vf へ近づく |
| t_op = τ ln{(Vf − V0) / (Vf − Vref)} | 動作時間。事故の電流 (Vf) が大きいほど短い (反限時) |

V0 は事故の前 (常時の電流) の Vs、Vf は事故の後の Vs。Vf が Vref 以下なら、いつまでも動かない。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/12-power-systems/circuit/08-overcurrent-relay.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 過電流継電器 (比較器 U1・リレー K1・自己保持)
style:
  standard: jis
parts:
  VCC: vcc 2,1 5V
  RL1: resistor 2,1 2,3 470
  VCC: vcc 4,1 5V
  RL2: resistor 4,1 4,2 150
  S1: switch 4,2 4,3
  K1: relay 6,5 r180 G5V-2
  H: port 5.9,3.8
  Rs: resistor 4,6.5 4,9 10 i=I
  M1: voltmeter 2,6.5 2,9 l=$\mathrm{CH1}$
  M: port 1,6.5
  D1: diode 8,6.2 8,4 1N4148
  VCC: vcc 8,4 5V
  Q1: npn 6.55,7.8 mirror 2SC1815
  H: port 5.2,7.2
  RST: switch-nc 5.2,7.2 5.2,8.5 l=$\mathrm{RST}$
  M: port 9,4
  Rf: resistor 9,4 10.5,4 10k
  M2: voltmeter 10.5,4.6 10.5,6.6 l=$\mathrm{CH2}$
  Cf: ecap 11.2,4 11.2,6 100u
  U1: opamp 15,4.2 +up LM393
  VCC: vcc 13,5.4 5V
  R1: resistor 13,5.4 13,7 24k
  R2: resistor 13,7 13,9 1k
  VCC: vcc 17,2.5 5V
  Rp: resistor 17,2.5 17,4.2 1k
  G1: ground 4,9
  G2: ground 5.2,9
  G3: ground 6.55,9
  G4: ground 11.2,9
  G5: ground 13,9
wires:
  - 2,3 -- 4,3
  - K1.COM2 |- 4,3
  - K1.COM1 |- 5.9,3.8
  - K1.NC2 |- 4,6.5
  - 1,6.5 -- 2,6.5 -- 4,6.5
  - 2,9 -- 4,9
  - K1.A2 |- 8,4
  - K1.A1 |- 6.55,6.2
  - K1.NO1 |- 6.55,6.2
  - 6.55,6.2 -- 8,6.2
  - 6.55,6.2 |- Q1.C
  - Q1.E |- 6.55,9
  - 5.2,8.5 -- 5.2,9
  - 10.5,4 -- 11.2,4 -| U1.+
  - 10.5,4 -- 10.5,4.6
  - 10.5,6.6 -- 10.5,9 -- 11.2,9
  - 11.2,6 -- 11.2,9
  - 13,7 -| U1.-
  - U1.out -- 16,4.2 -- 17,4.2
  - 16,4.2 -- 16,1.5 -- 8.5,1.5
  - 8.5,1.5 |- Q1.B
spice:
  U1: vp=5 vn=0
```

</details>

- 電源は 5 V の USB AC アダプタ (0.5 A 以上)。リレーのコイル (100 mA) の逆起電力から AD3 を守るため、AD の Supplies は使わない
- 負荷: RL1 (470 Ω) が常時の負荷で 10.4 mA。S1 を閉じると RL2 が並列に入る (事故)。RL2 は 330 Ω と
  150 Ω を差し替えて、事故の大きさを 2 段にする。電流は K1 の b 接点 (COM2–NC2) を通り、Rs (10 Ω) で
  GND へ戻る。Rs の上の端が M (CH1)
- 継電器の部分: M から Rf (10 kΩ (キロオーム)) と Cf (100 µF (マイクロファラド)) で遅らせた T (CH2) を、
  U1 (LM393) の + 入力で整定値 Vref (R1 と R2 の分圧で 0.2 V) と比べる。T が Vref を超えると U1 の出力
  (オープンコレクタ) が開き、Rp (1 kΩ) から Q1 (2SC1815) のベースに 4.3 mA 流れ、K1 (G5V-2) のコイルが入る
- 自己保持: K1 が入ると a 接点 (NO1–COM1) が閉じ、コイルの下の端を RST (押すと開くボタン) を通して
  GND に落とす。b 接点 (COM2–NC2) が開いて負荷が切れ、M と T が 0 V に戻っても、K1 は入ったまま。
  図の H は同じ線 (つながっている) で、線の交差を避けるために名前で結んだ。M も同じ
- D1 (1N4148) はコイルの逆起電力を逃がす (回路の本の 7-1 と同じ)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/12-power-systems/breadboard/08-overcurrent-relay.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと電源・Analog Discovery
board: half
parts:
  U1: dip8 @ e8 LM393
  R1: resistor h9 h4 24k cap=above
  R2: resistor i9 i6 1k
  Rp: resistor j8 +b8 1k
  Q1: transistor i15(B) i16(C) i17(E) 2SC1815
  D1: diode j16 +b16 1N4148
  K1: relay @ f16
  RST: switch-nc j19 -b19
  Rf: resistor b13 b21 10k
  Cf: capacitor/electrolytic c13 c12 100u cap=left
  Rs: resistor d21 d25 10 cap=above
  RL1: resistor a4 +t4 470
  S1: switch b4 b2
  RL2: resistor a2 +t2 150 cap=left
  PWR:
    type: device
    at: top
    label: 電源 5V (USB AC アダプタ)
    pins: ["+", "-"]
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Scope)
    pins: [2+, 2-, 1+, 1-]
wires:
  - PWR.+ -- +t6 red
  - PWR.- -- -t7 black
  - a8 -- +t8 red
  - a10 -- -t10 black
  - a11 -- -t11 black
  - a12 -- -t12 black
  - a16 -- +t16 red
  - a25 -- -t25 black
  - j4 -- +b4 red
  - j6 -- -b6 black
  - j11 -- -b11 black
  - j17 -- -b17 black
  - g8 -- g15 yellow
  - h13 -- h10 green
  - e13 -- f13 green
  - g23 -- g16 white
  - d19 -- d4 orange [v0]
  - AD.2+ -- a13 green
  - AD.2- -- -t14 black
  - AD.1+ -- a21 blue
  - AD.1- -- -t22 black
  - +t30 -- +b30 red
  - -t29 -- -b29 black
```

</details>

- 上の赤・青のレールと下の赤・青のレールは、右端 (29・30 列) でつなぐ。どちらも +5 V と GND
- U1 (LM393、切り欠きを左) は 8〜11 列。下の段が 1 番 OUT (8 列)・2 番 IN− (9 列)・3 番 IN+ (10 列)・4 番 GND (11 列)、
  上の段が 8 番 VCC (8 列)・7〜5 番 (2 回路目、9〜11 列)。使わない 2 回路目の入力 (10・11 列の上) は GND に落とす
- 整定: R1 (24 kΩ、4〜9 列) と R2 (1 kΩ、6〜9 列) の分圧を 9 列 (IN−) に。Rp (1 kΩ) は 8 列 (OUT) と下の赤いレールの間に立てる
- OUT (8 列) から黄の線で 15 列の Q1 のベースへ。Q1 (2SC1815) は平らな面を奥に向けて B C E の順 (15・16・17 列)
- K1 (G5V-2) は 16〜23 列。下の段が A1 (16 列)・COM1 (19 列)・NC1 (21 列)・NO1 (23 列)、上の段が A2 (16 列)・
  COM2 (19 列)・NC2 (21 列)・NO2 (23 列)。コイルの A2 は +5 V、A1 は Q1 のコレクタと D1 のアノード (16 列)。
  白い線 (23 列 → 16 列) が自己保持の線で、COM1 (19 列) は RST を通して GND へ
- 負荷: 上の赤いレール → RL1 (4 列に立てる) と RL2 (2 列に立てる) + S1 (2〜4 列) → 4 列 → 橙の線 (d 行) →
  COM2 (19 列) → NC2 (21 列) = M。M から Rs (21〜25 列) で GND、Rf (21〜13 列) で T
- T (13 列) に Cf (+ が 13 列、− が 12 列) と CH2。溝をまたぐ緑の線と下の段の緑の線で U1 の IN+ (10 列) へ
- RL2 (150 Ω) は事故のあいだ 0.14 W 消費するので 1/2 W のものにする。電流は最大 40 mA (負荷) + 100 mA
  (コイル) で、ブレッドボードの 1 穴の 200 mA に収まる

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| U1 | 2 回路の比較器 | LM393 (1 回路だけ使う) |
| K1 | リレー (2 回路の c 接点) | Omron G5V-2 (コイル 5 V・100 mA、50 Ω) |
| Q1 | NPN トランジスタ | 2SC1815 |
| D1 | 小信号ダイオード | 1N4148 |
| R1・R2 | 抵抗 | 24 kΩ・1 kΩ (整定 0.2 V) |
| Rp | 抵抗 | 1 kΩ (U1 の出力のプルアップ兼 Q1 のベース抵抗) |
| Rf・Cf | 抵抗・電解コンデンサ | 10 kΩ・100 µF (16 V 以上。τ = 1 s) |
| Rs | 抵抗 | 10 Ω (シャント) |
| RL1 | 抵抗 | 470 Ω (常時の負荷) |
| RL2 | 抵抗 (差し替え) | 330 Ω と 150 Ω (1/2 W)。動かない例に 1 kΩ |
| S1 | スイッチ | 事故を起こす |
| RST | 押すと開くボタン (b 接点) | 自己保持を解く |
| — | 電源 | 5 V の USB AC アダプタ (0.5 A 以上) — リレーのコイル (100 mA) の逆起電力から AD3 を守るため (電力は USB 給電の Supplies の目安 1 W に収まる) |
| — | 計器 | Analog Discovery 3 の Scope (CH1 = M、CH2 = T)。GND を電源の − と共通にする |

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Scope | CH1 = M (Rs の電圧 = I × 10 Ω)、CH2 = T。どちらも 100 mV/div、Position で 0 V を中央から 3 目盛下げる。Time base 200 ms/div |
| Trigger | CH1 の立ち上がり、0.25 V、Single (1 回だけ取る)。トリガ点を左から 2 目盛めに置く |
| Cursors | X1 を事故 (CH1 の立ち上がり)、X2 を遮断 (CH1 が 0 に落ちる所) に置き、ΔX が動作時間 |

手順: S1 を開いたまま電源を入れ、CH1 が 0.104 V になるのを確かめる。Scope を Single で待たせ、S1 を閉じる。
遮断したら S1 を開き、**5 秒ほど待ってから** RST を押す (Cf が常時の 0.104 V に戻るのを待つ。戻る前に
S1 を閉じると、動作時間が短く出る)。RL2 を差し替えて同じことをする。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/12-power-systems/scope/08-overcurrent-relay.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 RL2 = 150 Ω — T が 0.2 V に届く 0.385 s 後に遮断する
time: 200ms/div
trigger: ch1 rising 0.25V at -3div
ch1: {wave: "= 0.104V + 0.300V*step(t) - 0.404V*step(t - 385ms)", range: 100mV/div, position: -3div}
ch2: {wave: "= 0.104V*(1 - step(t)) + step(t)*(1 - step(t - 385ms))*(0.404V - 0.300V*exp(-t/1s)) + step(t - 385ms)*0.200V*exp(-(t - 385ms)/1s)", range: 100mV/div, position: -3div}
cursors: [1ms, 386ms]
```

</details>

CH1 (M) は事故で 0.104 V から 0.404 V に跳び、0.385 s 後にリレーが負荷を切って 0 V になる。CH2 (T) は τ = 1 s で
0.404 V へ向かって上がり、0.200 V (整定) を越えた所で遮断が起きる。遮断の後は Cf の電荷が Rf と Rs を通って抜け、
T はゆっくり下がる。

### オシロスコープと信号発生器

CH1 も CH2 も GND 基準なので、汎用オシロでも図1 のまま測れる
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md))。グランドクリップは 2 本とも GND。
信号発生器は使わない。0.1 V 台の変化を 1 秒の単位で見るので、オシロは **Single (ノーマルでも可) のトリガ**と
**200 ms/div** にし、垂直は DC 結合の 100 mV/div。デジタル オシロなら波形の記録 (ロール) モードでもよい。

## 見るべき値

計算値。電源 5.00 V、Rs = 10 Ω、RL1 = 470 Ω、整定 0.2 V (20 mA)、τ = 1.00 s。接点の抵抗は 0 とした。

| 事故の負荷 RL2 | 事故の電流 | Vf (CH1) | 整定の何倍 | 動作時間 (CH2 が 0.2 V に届くまで) |
| --- | --- | --- | --- | --- |
| なし (常時) | 10.4 mA | 0.104 V | 0.52 | 動かない |
| 1 kΩ | 15.2 mA | 0.152 V | 0.76 | 動かない (Vf < 0.2 V) |
| 330 Ω | 24.5 mA | 0.245 V | 1.23 | 1.14 s |
| 150 Ω | 40.4 mA | 0.404 V | 2.02 | 0.385 s |

分かること:

- **整定値を超えない電流 (1 kΩ のとき) では、いつまで待っても動かない。** 超えると動き、電流が大きいほど
  動作時間が短い。330 Ω と 150 Ω では電流が 1.65 倍、動作時間は約 1/3
- 実物の OCR は、動作時間と電流の関係 (限時特性) を時間整定 (タップ) と電流整定で選ぶ。事故点に近い
  継電器ほど短く整定し、上位の継電器はそれより長くして、事故の区間だけを切り離す (保護協調)
- 自己保持で、遮断の後に電流が 0 になっても切ったまま。**原因を取り除いてから人が戻す**のが保護の基本。
  自己保持の回路そのものはシーケンス制御の 11-12 で扱う
- 動作時間は Cf の誤差 (電解コンデンサは ±20 % が多い) と LM393 の入力オフセット (最大 5 mV、整定の 2.5 %) で
  ずれる。合わなければ Cf と整定の実測値で計算し直す (目安)

## LTspice での確かめ

`sim/08-overcurrent-relay.cir` で、5 V の電源、RL1・Rs・Rf・Cf の回路に t = 6 s で RL2 を並列に入れる過渡解析を
行い、T が 0.2 V を越える時刻を読んだ。比較器とリレーは置いていない (接点は閉じたまま。動いた後の自己保持は
回路の動きで、算術でも SPICE でも数は出ない)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 常時の V0 | 0.104 V | 0.104 V | 合う |
| Vf (1 kΩ / 330 Ω / 150 Ω) | 0.152 / 0.245 / 0.404 V | 0.152 / 0.245 / 0.404 V | 合う |
| 動作時間 (330 Ω) | 1.14 s | 1.138 s | 合う |
| 動作時間 (150 Ω) | 0.385 s | 0.386 s | 合う |
| 1 kΩ で T の最大 | 0.2 V に届かない | 0.152 V | 合う |
| Q1 のベース電流 | 4.3 mA | (算術) (5 − 0.7) V ÷ 1 kΩ = 4.3 mA。コイル 100 mA に対して 23 倍の余裕 | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Scope の節)。LM393 の出力と入力オフセットは
[TI LM393 データシート](https://www.ti.com/lit/ds/symlink/lm393.pdf)、リレーのコイルの値は回路の本の
[7-1](../../01-circuits/07-power/01-relay-driver.md) と同じ G5V-2 の値。

参考: [過電流継電器 (Wikipedia)](https://ja.wikipedia.org/wiki/過電流継電器)、[保護継電器 (Wikipedia)](https://ja.wikipedia.org/wiki/保護継電器)
