---
book: denken
chapter: 12
id: 12-5
title: フェランチ効果 — 軽負荷で受電端の電圧が上がる (π 形のモデル)
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 12-5 フェランチ効果 — 軽負荷で受電端の電圧が上がる (π 形のモデル)

長い送電線やケーブルは、線路の R と L のほかに、電線と大地の間の**静電容量 C** を持つ。12-2 では R と L だけの
線路を見た。ここでは C を両端に半分ずつ置いた **π (パイ) 形のモデル**にする。負荷が重いと受電端の電圧は
送電端より下がるが、**夜間などの軽負荷では、C の充電電流 (進み電流) が線路の L を流れて受電端の電圧を押し上げ**、
送電端より高くなる。これがフェランチ効果。負荷を外したときと 100 Ω (オーム) をつないだときで受電端の電圧を比べる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| V̇r = V̇s − (R + jωL) İ (ω はオメガ) | 受電端の電圧は、送電端から線路の電圧降下をベクトルで引いたもの |
| İ = jωCr V̇r (無負荷) | 無負荷のとき線路を流れるのは受電端の C の充電電流だけ。V̇r より 90° 進む |
| Vr / Vs = 1 / \|1 − ω²LCr + jωRCr\| | 無負荷の受電端の電圧の比。ω²LCr が大きいほど 1 を超える |
| ω²LCr ∝ (線路の長さ)² | L も C も長さに比例するので、上がり方は長さの 2 乗で効く。長いケーブルほど目立つ |

送電端の C (Cs) は送電端の電圧に直に掛かるので、Vr を変えない (送電端の電源から余分に充電電流を取るだけ)。
試験の π 形の図と同じ形にするために置いた。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/12-power-systems/circuit/05-ferranti-effect.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 パイ形の線路 (Cs・Rline・Lline・Cr) と、S1 で入れる負荷
style:
  standard: jis
  pitch: 1.2
parts:
  W1: sine 1,3 1,7 l=$\mathrm{W1}$
  M1: voltmeter 3,3 3,7 l=$\mathrm{CH1}$
  Cs: capacitor 5,3 5,7 470n
  Rline: resistor 6,3 8,3 10 i=I
  Lline: inductor 8,3 10,3 10m
  Cr: capacitor 11,3 11,7 470n
  M2: voltmeter 14,3 14,7 l=$\mathrm{CH2}$
  S1: switch 16,3 16,5
  Rload: resistor 16,5 16,7 100
  G1: ground 1,7
wires:
  - 1,3 -- 3,3 -- 5,3 -- 6,3
  - 10,3 -- 11,3 -- 14,3 -- 16,3
  - 1,7 -- 3,7 -- 5,7 -- 11,7 -- 14,7 -- 16,7
notes:
  - text 3,8 blue: 送電端
  - text 14,8 blue: 受電端
```

</details>

- W1 は AD の波形発生器。1 kHz、振幅 1 V。Rline (10 Ω) と Lline (10 mH、1 kHz で 62.8 Ω) が線路の直列の分、
  Cs と Cr (470 nF ずつ、1 kHz で 339 Ω) が線路の対地の静電容量を両端に半分ずつ置いたもの
- CH1 (M1) が送電端の電圧 Vs、CH2 (M2) が受電端の電圧 Vr。どちらも GND 基準
- S1 を開くと無負荷 (軽負荷)、閉じると Rload (100 Ω) が入る (重負荷)
- 実物の送電線では C は線路に沿って分かれて付いている。π 形はそれを両端の 2 つにまとめた近似で、
  試験の計算もこの形で行う

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/12-power-systems/breadboard/05-ferranti-effect.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  Rline: resistor d3 d8 10
  Lline: inductor/axial c8 c14 10m
  S1: switch b14 b20
  Rload: resistor c20 c24 100
  Cs: capacitor/film j3 -b3 470n
  Cr: capacitor/film j14 -b14 470n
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
  - AD.2- -- -t17 black
  - a24 -- -t24 black
  - e3 -- f3 yellow
  - e14 -- f14 blue
  - -t29 -- -b29 black
```

</details>

- 3 列が送電端。W1 (黄)・CH1 の 1+ (橙)・Rline の入口が集まり、溝をまたぐ黄の短い線で下のブロックへ降りて
  Cs (j3 と下の青いレールの間) に届く
- Rline (3〜8 列) → Lline (8〜14 列) と進み、14 列が受電端。CH2 の 2+ (青)・S1・Cr (下のブロック、j14 と
  下の青いレールの間) が集まる
- S1 (14〜20 列) を挿すと Rload (20〜24 列) が入り、24 列から上の青いレール (GND) へ戻る。S1 を抜けば無負荷
- 29 列の黒い線で上下の青いレールをつなぐ。1−・2− は上の青いレール
- W1 の電流は最大 8.7 mA (重負荷、計算値)。この本の目安の 10 mA (0-1) に収まる

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| Rline | 抵抗 | 10 Ω (線路の抵抗) |
| Lline | アキシャルのコイル | 10 mH (線路のリアクタンス。巻線抵抗の数 Ω〜数十 Ω が Rline に足される) |
| Cs・Cr | フィルムコンデンサ | 470 nF (線路の対地の静電容量の半分ずつ) |
| S1 | スイッチ (ジャンパ線でもよい) | 負荷を入れる・外す |
| Rload | 抵抗 | 100 Ω (重負荷) |
| — | 計器・電源 | Analog Discovery 3 の W1 と Scope (CH1・CH2) |

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、1 kHz、Amplitude 1 V、Offset 0 V |
| Scope | CH1 = 送電端の電圧、CH2 = 受電端の電圧。どちらも 500 mV/div (同じ尺度で高さを比べる)。Average を 16 回 |
| Measure | CH1・CH2 の Maximum (振幅)、CH1 に対する CH2 の Phase |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/12-power-systems/scope/05-ferranti-effect-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 S1 を開く (無負荷) — 受電端 (CH2) が送電端より 23 % 高い
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: sine 1kHz 1.227V phase -2.1deg, range: 500mV/div}
measure: [vmax, phase]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/12-power-systems/scope/05-ferranti-effect-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 S1 を閉じる (Rload 100 Ω) — 受電端は 0.888 V に下がり 35.7° 遅れる
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: sine 1kHz 0.888V phase -35.7deg, range: 500mV/div}
measure: [vmax, phase]
```

</details>

### オシロスコープと信号発生器

CH1 も CH2 も GND 基準なので、汎用オシロでも図1 のまま測れる ([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md))。
グランドクリップは 2 本とも GND (上の青いレール)。W1 は FG の OUT (Sine、1 kHz、High-Z) に読み替える。

- FG の出力の 50 Ω に Cs と線路の電流 (合わせて振幅 6.6〜8.7 mA) が流れ、送電端の電圧が数 % 下がる。
  **CH1 (送電端) の振幅が 1.00 V になるよう FG の振幅を合わせ直す** (S1 を切り替えるたびに)。
  比 Vr / Vs は送電端で測っているので、FG の 50 Ω の影響を受けない
- Vpp で入れる機種は、CH1 が 2.00 Vpp になるよう合わせる

## 見るべき値

計算値。Rline = 10 Ω、Lline = 10 mH (巻線抵抗は 0 とした)、Cs = Cr = 470 nF、1 kHz、送電端の振幅 1 V。

| 状態 | 受電端 Vr (CH2) | Vs に対する Vr の位相 | 線路の電流 I | W1 の電流 | 分かること |
| --- | --- | --- | --- | --- | --- |
| S1 を開く (無負荷) | 1.227 V | −2.1° | 3.62 mA | 6.58 mA | 負荷が無いのに Vr が Vs より高い |
| S1 を閉じる (100 Ω) | 0.888 V | −35.7° | 9.26 mA | 8.74 mA | 重負荷では 12-2 と同じく Vr が下がる |

無負荷の 1.227 V は 1 / (1 − ω²LCr) = 1 / (1 − 0.186) = 1.228 にほぼ等しい (Rline の分の差は 0.1 %)。
線路の電流 3.62 mA は Cr の充電電流 (ωCr × Vr) そのもの。I は Vr より 90° 進み、Lline の電圧
(ωL × I = 0.228 V) は I よりさらに 90° 進むので、**Vr と逆向き**になる。線路の電圧降下が負になり、
Vs = Vr − 0.228 V、つまり Vr = 1 + 0.228 ≒ 1.23 V。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/12-power-systems/graph/05-ferranti-effect.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図5 無負荷の Vr は周波数 (線路の長さ) の 2 乗でふくらむ
x: 周波数 Hz 100..1.5k
y: 受電端の振幅 V 0..2
lines:
  無負荷の Vr V: 1/sqrt((1-(2*pi*x)^2*10m*470n)^2+(2*pi*x*10*470n)^2)
notes:
  - mark 500
  - mark 1k
```

</details>

周波数を 500 Hz に下げると上がり方は 4.9 %、1 kHz で 22.7 % と、2 倍で約 4.6 倍になる。ω²LC が効くので、
周波数を 2 倍にするのは、L と C がどちらも 2 倍の線路 (長さ 2 倍) と同じ。W1 の周波数を 500 Hz と 1 kHz に
して確かめる (500 Hz では 1 V と 1.049 V で、差は 50 mV ほどなので Measure の数で読む)。

分かること:

- **フェランチ効果は、進み電流が線路の L を流れて電圧が上がる現象。** 負荷の遅れ電流が L で電圧を下げる
  (12-2) のと向きが逆になる
- 架空線より C の大きい**地中ケーブル**の系統や、長い送電線で、**夜間や休日の軽負荷**のときに起きやすい
- 抑えるには受電端に**分路リアクトル**を入れて C の進み電流を打ち消すか、電力用コンデンサを切り離す。
  コンデンサとリアクトルを負荷に合わせて入れ替える調相は 12-6 で扱う
- 送電端の Cs は Vr を変えなかった (理想の電源のとき)。試験の π 形の計算でも、送電端の C は送電端の電流
  (充電電流) だけを変える

## LTspice での確かめ

`sim/05-ferranti-effect.cir` で、1 V・1 kHz の AC 解析を無負荷と Rload = 100 Ω について、また 500 Hz の
無負荷を行った (理想の計器、巻線抵抗は 0)。位相の符号は .meas が逆に出たので、
波形と手計算で遅れと確かめた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 無負荷の Vr (1 kHz) | 1.227 V、−2.1° | 1.227 V、2.1° 遅れ | 合う |
| 100 Ω の Vr | 0.888 V、−35.7° | 0.888 V、35.7° 遅れ | 合う |
| 線路の電流 (無負荷 / 100 Ω) | 3.62 mA / 9.26 mA | 3.62 mA / 9.26 mA | 合う |
| W1 の電流 (無負荷 / 100 Ω) | 6.58 mA / 8.74 mA | 6.58 mA / 8.74 mA | 合う |
| 無負荷の Vr (500 Hz) | 1.049 V | 1.049 V | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Scope の節)。

参考: [フェランチ効果 (Wikipedia)](https://ja.wikipedia.org/wiki/フェランチ効果)
