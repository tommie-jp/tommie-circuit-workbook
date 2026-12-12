---
book: denken
chapter: 12
id: 12-6
title: 調相 — 受電端のコンデンサで電圧を保つ
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 12-6 調相 — 受電端のコンデンサで電圧を保つ

工場やモータの多い負荷は**遅れ力率**で、遅れの電流 (遅れの無効電力) が線路のリアクタンス X を流れると、
受電端の電圧が大きく下がる。受電端に**電力用コンデンサ**を入れて進みの無効電力を出すと、線路を流れる
遅れの電流が減り、電圧が戻る。負荷に合わせて無効電力を出し入れして電圧を保つのが**調相**。12-2 の
R + L の線路の先に遅れ力率の負荷 (抵抗とコイルの並列) を置き、コンデンサを入れて受電端の電圧を送電端と
同じにする。逆に軽負荷のままコンデンサを残すと、12-5 と同じ向きに電圧が上がりすぎることも見る。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| V̇s = V̇r + (R + jX) İ | 送電端と受電端の電圧の関係 (12-2)。X = ωL (ω はオメガ) |
| ΔV ≒ (R P + X Q) / Vr | 電圧降下の近似式。P は有効電力、Q は遅れの無効電力 (進みなら負) |
| Q_L = Vr² / X_L、Q_C = Vr² ωC | 負荷のコイルの遅れの無効電力と、コンデンサの進みの無効電力 (Vr は実効値) |

近似式の X Q の項が、R P の項より大きくなりやすい (送電線は R より X が大きい)。Q を小さく、あるいは
負 (進み) にすれば ΔV を 0 にできる。これがコンデンサで電圧を保つ理屈。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/12-power-systems/circuit/06-phase-modifying-capacitor.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 線路 (Rline・Lline) と遅れ力率の負荷、調相用の C1
style:
  standard: jis
  pitch: 1.2
parts:
  W1: sine 1,3 1,7 l=$\mathrm{W1}$
  M1: voltmeter 3,3 3,7 l=$\mathrm{CH1}$
  Rline: resistor 4,3 6,3 10 i=I
  Lline: inductor 6,3 8,3 10m
  M2: voltmeter 10,3 10,7 l=$\mathrm{CH2}$
  S1: switch 12,3 12,5
  C1: capacitor 12,5 12,7 1u
  S2: switch 15,3 15,5
  Rload: resistor 15,5 15,7 220
  Lload: inductor 17,5 17,7 33m
  G1: ground 1,7
wires:
  - 1,3 -- 3,3 -- 4,3
  - 8,3 -- 10,3 -- 12,3 -- 15,3
  - 15,5 -- 17,5
  - 1,7 -- 3,7 -- 10,7 -- 12,7 -- 15,7 -- 17,7
notes:
  - text 12,8 blue: 調相
  - text 16,8 blue: 負荷
```

</details>

- W1 は AD の波形発生器。1 kHz、振幅 0.5 V。Rline (10 Ω (オーム)) と Lline (10 mH、X = 62.8 Ω) が線路
- 負荷は Rload (220 Ω) と Lload (33 mH、1 kHz で 207 Ω) の並列。Rload が有効電力を、Lload が遅れの
  無効電力を使う (誘導電動機の多い負荷のモデル)。S2 で負荷を入れたり外したりする
- C1 (1 µF (マイクロファラド)、1 kHz で 159 Ω) が受電端の電力用コンデンサ。S1 で入れたり外したりする
- CH1 (M1) が送電端の電圧、CH2 (M2) が受電端の電圧。どちらも GND 基準

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/12-power-systems/breadboard/06-phase-modifying-capacitor.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  Rline: resistor d3 d8 10
  Lline: inductor/axial c8 c14 10m
  S1: switch b14 b18
  C1: capacitor/film c18 c22 1u
  S2: switch g14 g20
  Rload: resistor f20 f25 220
  Lload: inductor/axial i20 i28 33m cap=above
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1+, W1, 1-, 2+, 2-]
wires:
  - AD.GND -- -t1 black
  - AD.W1 -- a3 yellow
  - AD.1+ -- b3 orange
  - AD.1- -- -t6 black
  - AD.2+ -- a14 blue
  - AD.2- -- -t16 black
  - a22 -- -t22 black
  - e14 -- f14 blue
  - j25 -- -b25 black
  - j28 -- -b28 black
  - -t29 -- -b29 black
```

</details>

- 3 列が送電端 (W1 と CH1 の 1+)。Rline (3〜8 列) → Lline (8〜14 列) と進み、14 列が受電端 (CH2 の 2+)
- 上のブロック: S1 (14〜18 列) を挿すと C1 (18〜22 列) が入り、22 列から上の青いレール (GND) へ戻る
- 受電端は溝をまたぐ青い短い線で下のブロックの 14 列へ降りる。S2 (14〜20 列) を挿すと負荷が入る。
  Rload (20〜25 列) と Lload (20〜28 列) は 20 列で並び、25 列と 28 列から下の青いレールへ戻る
- 29 列の黒い線で上下の青いレールをつなぐ。1−・2− は上の青いレール
- W1 の電流は最大 5.2 mA (軽負荷で C1 を残したとき、計算値)。この本の目安の 10 mA (0-1) に収まる

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| Rline | 抵抗 | 10 Ω (線路の抵抗) |
| Lline | アキシャルのコイル | 10 mH (線路のリアクタンス) |
| C1 | フィルムコンデンサ | 1 µF (電力用コンデンサ) |
| Rload | 抵抗 | 220 Ω (負荷の有効電力の分) |
| Lload | アキシャルのコイル | 33 mH (負荷の遅れの無効電力の分) |
| S1・S2 | スイッチ (ジャンパ線でもよい) | C1 と負荷を入れる・外す |
| — | 計器・電源 | Analog Discovery 3 の W1 と Scope (CH1・CH2) |

コイルの巻線抵抗 (10 mH で数 Ω〜数十 Ω、33 mH ではもっと大きいことがある) は計算に入れていない。
巻線抵抗があると Vr は数 % ずれる。C1 を 0.68 µF と 1 µF で差し替え、Vr が 0.5 V に近いほうを使ってよい。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、1 kHz、Amplitude 0.5 V、Offset 0 V |
| Scope | CH1 = 送電端、CH2 = 受電端。どちらも 200 mV/div。Average を 16 回 |
| Measure | CH1・CH2 の Maximum (振幅)、CH1 に対する CH2 の Phase |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/12-power-systems/scope/06-phase-modifying-capacitor-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 S2 だけ閉じる (負荷あり・C1 なし) — 受電端は 0.365 V に下がる
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.5V, range: 200mV/div}
ch2: {wave: sine 1kHz 0.365V phase -10.0deg, range: 200mV/div}
measure: [vmax, phase]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/12-power-systems/scope/06-phase-modifying-capacitor-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 S1 も閉じる (C1 1 µF を入れる) — 受電端は 0.500 V に戻る
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.5V, range: 200mV/div}
ch2: {wave: sine 1kHz 0.500V phase -17.5deg, range: 200mV/div}
measure: [vmax, phase]
```

</details>

図4 では 2 本の振幅がそろい、受電端は送電端より 17.5° 遅れたまま。調相がそろえるのは電圧の**大きさ**で、
位相の差は有効電力を運ぶのに要る。

### オシロスコープと信号発生器

CH1 も CH2 も GND 基準なので、汎用オシロでも図1 のまま測れる
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md))。グランドクリップは 2 本とも GND。
W1 は FG の OUT (Sine、1 kHz、High-Z) に読み替え、FG の 50 Ω の分は **CH1 (送電端) の振幅が 0.500 V に
なるよう FG の振幅を合わせ直す** (S1・S2 を切り替えるたびに。Vpp で入れる機種は 1.00 Vpp)。
線電流を見たいときは Rline の両端を 2 ch の差で読むことになり、汎用オシロのグランドクリップは当てられない。
この題は電圧の大きさだけを見るので、線電流は計算で済ませる。

## 見るべき値

計算値。送電端の振幅 0.5 V、Rline = 10 Ω、Lline = 10 mH、Rload = 220 Ω、Lload = 33 mH、C1 = 1 µF、
1 kHz。コイルの巻線抵抗は 0 とした。

| 状態 | S1 (C1) | S2 (負荷) | 受電端 Vr (CH2) | Vs に対する位相 | 線電流 | 負荷の有効電力 |
| --- | --- | --- | --- | --- | --- | --- |
| 重負荷・調相なし | 開 | 閉 | 0.365 V | −10.0° | 2.42 mA | 0.303 mW |
| 重負荷・C1 を入れる | 閉 | 閉 | 0.500 V | −17.5° | 2.39 mA | 0.568 mW |
| 軽負荷・C1 を残す | 閉 | 開 | 0.822 V | −5.9° | 5.16 mA | 0 |
| 軽負荷・C1 を外す | 開 | 開 | 0.500 V | 0° | 0 | 0 |

受電端が 0.5 V (実効値 0.354 V) のとき、Lload の遅れの無効電力は Q_L = 0.125 / 207 = 0.60 mvar、C1 の
進みの無効電力は Q_C = 0.125 × 2π (π はパイ) × 1 kHz × 1 µF = 0.79 mvar (どちらも計算値)。**C1 は負荷の
遅れを打ち消すより少し多く進みを出している**。線路の R による電圧降下 (R P の項) と、線路の X が使う
無効電力の分まで、進みで埋めているため。

分かること:

- **C1 を入れると、同じ送電端の電圧で受電端の電圧が 0.365 V から 0.500 V に戻る。** 線電流はほとんど
  変わらない (2.42 → 2.39 mA) のに、負荷に届く有効電力は 1.9 倍になる。線路の損失の割合は
  9.7 % から 5.0 % に下がる
- **軽負荷のまま C1 を残すと、受電端は 0.822 V (送電端の 1.64 倍) に上がる。** C1 の進み電流が Lline を
  流れるので、12-5 のフェランチ効果と同じ向き。だから電力用コンデンサは**負荷に合わせて入れたり
  外したり**する。長いケーブルの系統では、軽負荷のときに**分路リアクトル**を入れて、線路の C の進みを打ち消す
- 調相の設備には、電力用コンデンサと分路リアクトルのほかに、無効電力を連続に変えられる同期調相機や
  静止形無効電力補償装置 (SVC) がある
- 3-7 の力率改善は需要家の側で線電流を減らす話、この題は電力会社の側で電圧を保つ話。同じコンデンサで、
  見る量が違う

## LTspice での確かめ

`sim/06-phase-modifying-capacitor.cir` で、振幅 0.5 V・1 kHz の AC 解析を表の 3 つの状態について行った
(理想の計器、巻線抵抗は 0)。位相の符号は .meas が逆に出たので、手計算で遅れと確かめた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 重負荷・調相なしの Vr | 0.365 V、10.0° 遅れ | 0.365 V、10.0° 遅れ | 合う |
| 重負荷・C1 ありの Vr | 0.500 V、17.5° 遅れ | 0.500 V、17.5° 遅れ | 合う |
| 軽負荷・C1 を残した Vr | 0.822 V、5.9° 遅れ | 0.822 V、5.9° 遅れ | 合う |
| 線電流 (3 つの状態) | 2.42 / 2.39 / 5.16 mA | 2.42 / 2.39 / 5.16 mA | 合う |
| 負荷の有効電力 (調相なし / あり) | 0.303 / 0.568 mW | (算術) Vr² / 2 / 220 Ω = 0.303 / 0.568 mW | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Scope の節)。

参考: [静止型無効電力補償装置 (Wikipedia)](https://ja.wikipedia.org/wiki/静止型無効電力補償装置)、[フェランチ効果 (Wikipedia)](https://ja.wikipedia.org/wiki/フェランチ効果)
