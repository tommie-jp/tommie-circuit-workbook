---
book: analog-discovery
chapter: 10
id: 10-2
title: 負荷過渡応答
tier: 100
source: 自作 (計器の操作は Digilent の Using the Oscilloscope と Using the Waveform Generator)
board: BB
---

# 10-2 負荷過渡応答

10-1 と同じブリッジ整流・平滑回路に、**2N7000 で on/off するもう 1 つの負荷**
(470 Ω (オーム)) を足す。この負荷が急に加わった瞬間、平滑コンデンサの電圧がどれだけ
沈み込み、リップルがどう増えるかを Scope の時間軸で見る。AD はこの回路に
電力を供給しない (10-1 と同じ) — 見ているだけ。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/10-power-noise/circuit/02-load-transient.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 ブリッジ整流・平滑と、切り替えできる追加負荷
parts:
  V1: sine 4,2 4,6 12.7
  D1: diode 4,2 6,4 1N4007
  D2: diode 4,6 6,4 1N4007
  D3: diode 2,4 4,2 1N4007
  D4: diode 2,4 4,6 1N4007
  Csmooth: capacitor 8,4 8,9 470u
  Rload: resistor 10,4 10,9 1k
  Radd: resistor 12,4 14,4 470
  Q1: nmos-e 15,6.3 mirror 2N7000
  Rg: resistor 19,6.5 17,6.5 1k
  Rgpd: resistor 17,6.5 17,9 100k
  AD:
    type: device
    at: 22,6
    label: Analog Discovery
    pins: [1+, 2+, W2, 1-, GND, 2-]
wires:
  - 6,4 -- 8,4
  - 8,4 -- 10,4
  - 10,4 -- 11,4
  - 11,4 -- 12,4
  - 14,4 -| Q1.D
  - 2,4 -- 2,9
  - 2,9 -- 8,9
  - 8,9 -- 10,9
  - 10,9 -- 15,9
  - Q1.S |- 15,9
  - 15,9 -- 17,9
  - 17,9 -- 20,9
  - Q1.G -| 17,6.5
  - AD.1+ -| 20.5,2 -- 11,2 -- 11,4
  - AD.2+ -| 17,6.5
  - AD.W2 -| 19,6.5
  - AD.1- -| 20,9
  - AD.GND -| 20,9
  - AD.2- -| 20,9
```

</details>

- Radd (470 Ω、**定格 1 W** — Q1 が on の間ほぼ V<sub>DC</sub> (11.3 V) が乗り、
  P ≒ V²/R ≒ 0.27 W になるため、1/4 W 品では足りない) と Q1 (2N7000) が直列で
  Rload と並列に入る、**切り替えられる追加負荷**。Q1 の G を W2 (0〜5 V の方形波)
  で開け閉めする
- **電源は 5 V ではなく 9 V の AC アダプタ** — 10-1 の整流・平滑の回路に負荷の変化を
  掛ける題なので、交流の電源が要る
- Rg (1 kΩ) はゲート電流の制限、Rgpd (100 kΩ) はゲートのプルダウン
  (W2 が出ていない間、ゲートを浮かせない)
- 1+ が出力電圧 (Rload の両端)、2+ が Q1 のゲート (スイッチのタイミング確認用)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/10-power-noise/breadboard/02-load-transient.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery (10-1 に追加負荷を足す)
board: half
parts:
  ADP:
    type: device
    at: top
    label: AC アダプタ 9V
    pins: ["~1", "~2"]
  D1: diode/do41 c6(A) c10(K)
  D2: diode/do41 d14(A) d10(K)
  D3: diode/do41 b3(A) b6(K)
  D4: diode/do41 b17(A) b14(K)
  Rload: resistor i10 i6 1k
  Csmooth: capacitor/electrolytic g10(+) g14(-) 470uF v=25V
  Radd: resistor b30 b26 470
  Q1: transistor g24(S) g25(G) g26(D) 2N7000
  Rg: resistor b21 b25 1k
  Rgpd: resistor d25 d18 100k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, W2, 1+, 1-, 2+, 2-]
wires:
  - ADP.~1 -- a6 orange
  - ADP.~2 -- a14 yellow
  - a3 -- -t3 black
  - a17 -- -t17 black
  - e10 -- f10 red
  - a10 -- +t10 red
  - j14 -- -b14 black
  - j6 -- -b6 black
  - -t16 -- -b16 black
  - a30 -- +t30 red
  - e24 -- f24 black
  - e25 -- f25 blue
  - e26 -- f26 purple
  - a24 -- -t24 black
  - a18 -- -t18 black
  - AD.GND -- -t20 black
  - AD.W2 -- a21 green
  - AD.1+ -- +t22 red
  - AD.1- -- -t23 black
  - AD.2+ -- a25 blue
  - AD.2- -- -t27 black
```

</details>

- Q1 (2N7000) は TO-92、**平らな面を見て左から S・G・D** (回路の教科書の
  2-5 と同じ実物の並び) を g24・g25・g26 に挿し、3 本とも溝越しの短い線で
  上ブロックへ上げる。D (26 列) に Radd (26〜30 列、DC+ 側は上の + レールへ) を渡し、
  S (24 列) は上の − レールへ落とす。G (25 列) が Rg (21 列から W2) と Rgpd
  (18 列から − レール) の節点で、2+ もここで読む
  ※ **実物で確かめる: onsemi の 2007 年版の図は S G D、2022 年版の表は D G S で食い違う。この教科書の図のピンの名前は 2007 年版 (S G D) に従う。実物はテスタで確かめる**
- 整流部・Rload・Csmooth は 10-1 と同じ配置 (DC+ が 10 列から上の + レール、DC− が
  上の − レール)。AD の GND・1−・2− と Q1 の S はその − レールへ集め、1+ は + レールで
  DC+ を読む。10-1 と同じ極性
- Radd・Q1・Rg・Rgpd のぶんだけ右 (18〜30 列) に足す

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W2: Square、**2 Hz**、Offset 2.5 V、振幅 2.5 V (0〜5 V のスイッチ) |
| Scope | CH1 = Rload の両端 (出力電圧)、CH2 = Q1 のゲート。トリガ = CH2 の立ち上がり、Single または Normal |
| 時間軸 | 50 ms/div 程度 (2 Hz の 1 周期 500 ms の一部が見える範囲) |

切り替わりの前 (CH1) と後 (CH3) で落ち着いた出力を、時間軸を 5 ms/div に縮めて並べた (モデルが定常に
落ち着くのに要る長さで、リップルは 6 周期入る)。
Q1 off (τ (タウ) = 1 kΩ × 470 µF (マイクロファラド)) と Q1 on (τ = 320 Ω × 470 µF) の 2 つの状態を、
9 V<sub>rms</sub>・60 Hz の全波整流とコンデンサ入力のモデルで計算した (2 つの状態を
同じ 100 mV/div で重ねたもので、切り替わりの瞬間そのものではない。CH3 は重ねるための
仮の置き場で、ゲートを見る CH2 とは別)。
縦は直流の 11 V を差し引いて (Scope の Offset を −11 V にして) 拡大してある。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/10-power-noise/scope/02-load-transient.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 Q1 on (CH3) ではリップルが約 3 倍になり、谷も下がる (モデル)
time: 5ms/div
trigger: ch1 falling
ch1: {wave: sine 60Hz 12.73V | abs | offset -1.4V | peak 470ms | offset -11V, range: 100mV/div, position: 0div}
ch3: {wave: sine 60Hz 12.73V | abs | offset -1.4V | peak 150.4ms | offset -11V, range: 100mV/div, position: 0div}
measure: [vpp, vmin]
```

</details>

モデルのリップルは Q1 off で 188 mVpp、on で 553 mVpp と、下の表の
201・628 mV より 1 割ほど小さく、谷の差 (Vmin の差) も 365 mV と、下の ΔV (Δ はデルタ) の 427 mV より
小さい。表の I/(f<sub>ripple</sub>・C) は放電が 1 周期
まるごと続くと見る近似で、実際は山の手前で充電が始まるぶん放電の時間が短い。
近似は上限側の見積もりと考えてよい。

## 見るべき値

計算値。10-1 と同じ V<sub>DC</sub> ≒ 11.3 V (9 V<sub>rms</sub> のピークからダイオード
2 段ぶんを引いた値)、C = 470 µF、リップル周波数 120 Hz (60 Hz 地域。50 Hz 地域では
100 Hz になり、下の値はどれも 1.2 倍になる)。

| 状態 | 負荷抵抗 | 平均電流 | リップル (peak-to-peak、120 Hz) |
| --- | --- | --- | --- |
| Q1 off (Rload だけ) | 1 kΩ | 11.3 mA | 約 201 mV (10-1 と同じ) |
| Q1 on (Rload ∥ Radd) | 320 Ω | 35.4 mA | 約 628 mV |

**50 Hz 地域 (100 Hz) では** Q1 off で約 240 mV、Q1 on で約 753 mV になる
(同じ電流で f<sub>ripple</sub> だけ 120 → 100 Hz に変わるぶん)。

Q1 が on になった瞬間の**追加の沈み込み**は、増えた電流ぶん (35.4 − 11.3 =
24.1 mA) がそのままリップルの式に乗る形で計算できる。

ΔV ≒ ΔI / (f<sub>ripple</sub> × C) = 24.1 mA / (120 Hz × 470 µF) ≒ **427 mV**
(50 Hz 地域・100 Hz なら約 513 mV)。

**Q1 が on になった瞬間、出力は 1 リップル周期 (約 8.3 ms) のうちに新しい
低いレベルまで沈み、そこから先は増えたリップル (約 628 mVpp) の
上を往復する。** レギュレータの無いこの電源では「元の電圧に戻る」ことは無く、
**新しい (低い) 平均値のまま**になる — 巻き線抵抗ぶんの追加の低下もあるはず
だが、変圧器の内部インピーダンスが分からないので定量化はしない (仮定を
増やさないための注記)。レギュレータを挟んだときの過渡応答は 10-3 (PSRR) の
続きで扱う。

## LTspice での確かめ

LTspice (1N4007 の一般的なモデル、V1 は 12.7 V のピーク・60 Hz、Q1 の ON 抵抗 約 4 Ω を足した 474 Ω を並列にした) では、
リップルは Q1 off で 165 mVpp、on で 494 mVpp、谷の差は 374 mV、平均は 11.02 V から 10.81 V に下がる (平均の電流は 11.0 mA から 33.8 mA に増える)。
上のモデル (188・553 mVpp、谷の差 365 mV) は、リップルが LTspice より 1 割余り大きく、谷の差はほぼ合う。
下の表の 201・628 mV と 427 mV は、どちらも上限側の見積りである (デッキは `sim/01-ripple-fft.cir`。10-1 と同じ回路で、Radd を足したもの)。

## 出典

自作。計器の名前と操作は Digilent の
[Using the Oscilloscope](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope)
と
[Using the Waveform Generator](https://digilent.com/reference/test-and-measurement/guides/waveforms-waveform-generator)。
