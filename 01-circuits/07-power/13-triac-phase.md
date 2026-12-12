---
book: circuits
chapter: 7
id: 7-13
title: トライアックの位相制御 (低圧 AC)
tier: 200
source: 自作
era: 古
---

# 7-13 トライアックの位相制御 (低圧 AC)

白熱電球の調光器や、扇風機・電動工具の速さの調節は、長く**トライアック**の位相制御で作られてきた。
トライアックは、ゲートに少しの電流を流すと 2 つの主端子 (MT1・MT2) の間が ON になり、主電流が 0 近くまで減るまで ON のまま残るスイッチだ。
電流の向きはどちらでもよいので、交流の正の半周期も負の半周期も切り替えられる。

**位相制御**は、交流の各半周期の途中 (位相角 α (アルファ)) でトライアックを点け、半周期の終わり (電流が 0 になる所) で自然に切れるのを待つ。
α が小さければ負荷にほぼ全部の電圧が掛かり、α が大きければ少しだけになる。点ける時刻を、抵抗とコンデンサ (RC) の遅れで決める。

**この題では商用電源 (AC 100 V) を使わない**。トランスの入った 12 V の AC アダプタ (出力が交流の品) の出力を使い、負荷は抵抗にする。
AC 100 V の調光器は、ゲートの前に DIAC (約 30 V で導通する素子) を置いて点ける時刻をそろえるが、12 V ではその電圧に届かないので、
RC の電圧を抵抗 1 本でゲートへ入れる。代わりに、ゲートの感度が高い (数 mA で点く) トライアックを使う。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/07-power/circuit/13-triac-phase.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 12 V の AC をトライアックで位相制御する (VR で点ける時刻を遅らせる)
parts:
  V1: sine 1.2,2 1.2,6 l=$\mathrm{AC}$
  M1: voltmeter 3.2,2 3.2,6 l=$\mathrm{CH1}$
  RL: resistor 4,2 5.2,2 220
  M2: voltmeter 5.8,2 5.8,6 l=$\mathrm{CH2}$
  TR1: triac 7.8,2.8 7.8,5.2 Z0103MA
  R1: resistor 8.8,2 10.2,2 1k
  VR: resistor-var 10.2,2 11.6,2 10k
  RG: resistor 11.6,2.8 11.6,4.2 1k
  C1: capacitor 12.8,2 12.8,6 1u
  G1: ground 7.8,6.4
wires:
  - 1.2,2 -- 3.2,2 -- 4,2
  - 5.2,2 -- 5.8,2 -- 7.8,2 -- 8.8,2
  - 7.8,2 -- 7.8,2.8
  - 11.6,2 -- 12.8,2
  - 11.6,2 -- 11.6,2.8
  - 11.6,4.2 -- 11.6,4.6
  - 11.6,4.6 -| TR1.g
  - 7.8,5.2 -- 7.8,6
  - 7.8,6 -- 7.8,6.4
  - 1.2,6 -- 3.2,6 -- 5.8,6 -- 7.8,6 -- 12.8,6
notes:
  - text 8.4,2.5: MT2
  - text 8.4,5.5: MT1
style:
  grid: on
  pitch: 1.2
```

</details>

- V1 は 12 V の AC アダプタの出力 (実効値 12 V、ピーク 12 × √2 ≈ 17 V)。トランスで商用電源から絶縁されているので、片側 (図の下の線) を
  AD3 の GND と共通にしてよい。周波数は商用電源と同じで、東日本は 50 Hz (周期 20 ms)、西日本は 60 Hz (16.7 ms)
- RL (220 Ω (オーム)、2 W) が負荷。ON の間のピークの電流は 17 V ÷ 220 Ω ≈ 77 mA、全部 ON で 12² ÷ 220 ≈ 0.65 W
- TR1 (Z0103MA、TO-92) は感度の高いゲートのトライアック。資料 (同じ系列の Z0103MN) では、ゲートを点ける電流 I<sub>GT</sub> は最大 3 mA
  (MT2 が負・ゲートが正の組み合わせだけ 5 mA)、保持電流 I<sub>H</sub> は最大 7 mA、ラッチ電流 I<sub>L</sub> は最大 7〜15 mA。
  77 mA の負荷なら、点いたあと ON のまま残れる
- R1 (1 kΩ) と VR (10 kΩ の可変抵抗) と C1 (1 µF (マイクロファラド)) が、点ける時刻を決める RC。C1 の電圧は MT2 の電圧より遅れて上がり、
  RG (1 kΩ) を通るゲートの電流が I<sub>GT</sub> に届いた所でトライアックが点く。VR を大きくするほど遅れ (α) が大きい。
  点いた瞬間に MT2 の電圧が約 1 V に落ちるので、残りの半周期のあいだ RC には電流が流れない
- 負の半周期では、C1 の電圧もゲートの電流も負になり、同じしくみで点く (トライアックは両向きのゲート電流で点く)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/07-power/breadboard/13-triac-phase.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 トライアックの位相制御 (− レールが AC の片側 = 共通)
board: half
parts:
  RL: resistor b2 b6 220
  TR1: triac d6(T2) d7(G) d8(T1) Z0103MA cap=below:3,0
  RG: resistor c7 c12 1k
  R1: resistor g6 g10 1k
  VR: potentiometer h10 h11 h12 10k
  C1: capacitor/film g12 g16 1u
  ACA:
    type: device
    at: top
    label: AC アダプタ 12V (交流出力)
    pins: [AC2, AC1]
  AD:
    type: device
    at: top
    label: AD3 (Scope)
    pins: [1+, 2+, 1-, 2-, GND]
wires:
  - ACA.AC1 -- a2 orange
  - ACA.AC2 -- -t1 black
  - a8 -- -t8 black
  - e6 -- f6 orange
  - i11 -- i12 white
  - e12 -- f12 green
  - j16 -- -b16 black
  - -t29 -- -b29 black
  - AD.1+ -- c2 blue
  - AD.2+ -- a6 yellow
  - AD.1- -- -t20 black
  - AD.2- -- -t22 black
  - AD.GND -- -t24 black
```

</details>

- AC アダプタの片側 (AC1、橙) を 2 列へ、もう片側 (AC2) を上の − レールへ。− レールがこの回路の共通 (MT1 の側) で、AD3 の GND もここ。上下の − レールは 29 列でつなぐ
- RL (2→6 列) の 6 列が MT2 の点。TR1 を 6・7・8 列に挿す (6 列 T2 = MT2、7 列 G、8 列 T1 = MT1)。8 列は − レールへ。
  **TO-92 のトライアックはピンの並びが作る会社で違う** (NXP・WeEn の資料は 1 番 T2・2 番 G・3 番 T1)。買った品の資料で確かめ、図の T2・G・T1 に合わせて挿す
- 6 列を橙の線で下のブロックへ下ろし、R1 (6→10 列)、VR (10〜12 列。真ん中のピン (ワイパ) を 12 列へ白の線で短絡して可変抵抗にする) と続ける。
  12 列が C1 の上の点で、C1 (12→16 列、16 列は − レール) と、緑の線で上のブロックの 12 列へ。上の 12 列から RG を G の 7 列へ
- Scope の 1+ (青) は AC1 の 2 列 (`c2`)、2+ (黄) は MT2 の 6 列 (`a6`)。1−・2−・GND は − レール
- ブレッドボードの範囲 (定常 12 V・ピーク 20 V 以下、1 穴 200 mA) の内側。AC アダプタは出力が交流の品 (トランス式) を使う。出力が直流の品ではこの回路は働かない

## 計器の設定

計器は Analog Discovery 3 の Scope (AC アダプタの出力と MT2 の電圧)。点ける時刻は時間の波形で見る。電源は AC アダプタで、AD3 の Supplies と Wavegen は使わない。
Scope は 1+ を AC1、2+ を MT2 にして、2 ch とも 10 V/div、5 ms/div。重ならないよう CH1 を 2 目盛上、CH2 を 2 目盛下に置く。トリガは CH1 の立ち上がり 0 V。
Math に CH1 − CH2 (負荷 RL の電圧) を CH1 と同じ位置に重ねて出し、Measurements で Math の RMS を読む。図3 は 50 Hz で、VR を 6 kΩ にしたときの形。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/07-power/scope/13-triac-phase.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 MT2 の電圧 (CH2) は α = 73° で 0 V に落ちる (50 Hz・VR 6 kΩ)
time: 5ms/div
trigger: ch1 rising 0V at -3div
ch1: {wave: sine 50Hz 16.97V, range: 10V/div, position: 2div}
ch2: {wave: "= ch1 * step(cos(2 * pi * 100Hz * t - 1.279) - 0.288)", range: 10V/div, position: -2div}
math: {expr: ch1 - ch2, unit: V, range: 10V/div, position: 2div}
cursors: [0, 4.07ms]
measure: [vpp, rms, freq]
```

</details>

図3 は理想の形で、点いている間の MT2 の電圧 (約 0.8 V) は 0 V として描いた。各半周期の始め (0 から 4.07 ms) は TR1 が OFF で、MT2 は AC と同じ形に動く (RL にはほとんど電流が流れない)。
4.07 ms (α = 4.07 ÷ 10 × 180° ≈ 73°) で点くと、MT2 は 0 V 近くに落ち、残りの電圧が RL に掛かる (Math)。負の半周期 (10 ms から) も同じ遅れで点く。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| TR1 | トライアック (感度の高いゲート、TO-92) | Z0103MA (600 V・1 A、I<sub>GT</sub> 最大 3 mA、I<sub>H</sub> 最大 7 mA) |
| RL | 抵抗 (負荷、2 W) | 220 Ω (全部 ON で 0.65 W。2 W の半分の内側) |
| R1 | 抵抗 | 1 kΩ (VR を 0 にしたときの電流を抑える) |
| VR | 可変抵抗 | B10K (10 kΩ) |
| RG | 抵抗 (ゲート直列) | 1 kΩ |
| C1 | フィルムコンデンサ | 1 µF |
| — | 電源 | 12 V の AC アダプタ (出力が交流のトランス式。トライアックは交流で使う素子なので、5 V の直流では題にならない) |
| — | 計器 | Analog Discovery 3 の Scope (1+ = AC1、2+ = MT2、1−・2−・GND = 共通) |

## 見るべき値

表の値は LTspice の値で、実測ではない。トライアックのモデルのゲートの感度は 1.3 mA ほど (資料の最大 3 mA より敏感な側) で、実物は品ごとに違う。
実物で同じ α になる VR の位置は、表からずれる。RMS は Math (CH1 − CH2) の Measurements で読む。

| VR | α (50 Hz) | 負荷の電圧 (RMS、50 Hz) | α (60 Hz) | 負荷の電圧 (RMS、60 Hz) |
| --- | --- | --- | --- | --- |
| 0 Ω | 27° | 11.2 V | 29° | 11.4 V |
| 2 kΩ | 44° | 10.9 V | 47° | 11.0 V |
| 4 kΩ | 58° | 10.4 V | 63° | 10.3 V |
| 6 kΩ | 73° | 9.6 V | 80° | 9.2 V |
| 8 kΩ | 93° | 8.3 V | 104° | 7.4 V |
| 9 kΩ | 負の半周期だけ点く | 5.6 V | 負の半周期だけ点く | 4.5 V |
| 10 kΩ | 点かない | 0.5 V | 点かない | 0.5 V |

- **1 段の RC では α は 90° 前後までしか遅らせられない**。RC の遅れは 90° 未満で、遅らせるほど C1 の電圧も小さくなり、ゲートの電流が I<sub>GT</sub> に届かなくなる。
  届かなくなる境目で、急に点かなくなる (表の 9〜10 kΩ)。もっと遅らせたいときは RC を 2 段にする
- **境目では片方の半周期だけ点くことがある** (表の 9 kΩ)。ゲートを点ける電流は向きで違う (資料でも MT2 が負・ゲートが正の組み合わせは 5 mA)。
  片側だけ点くと負荷に直流の成分が乗り、トランスの負荷には良くない
- **50 Hz と 60 Hz で α が違う**。C1 のリアクタンス 1/(2πfC (π はパイ)) が 60 Hz で小さく (3.18 kΩ → 2.65 kΩ)、同じ VR でも遅れの角度が大きくなる。
  西日本で組むと、同じ VR の位置で少し暗い (負荷の電圧が低い) 側になる
- 理想 (点いている間の電圧を 0 とした) の負荷の電圧は 12 V × √(1 − α/π + sin 2α / (2π)) で、α = 73° なら 9.9 V。LTspice の 9.6 V との差は、点いている間の TR1 の電圧 (約 0.8 V) のぶん

## LTspice での確かめ

`sim/13-triac-phase.cir` で図1 を回した。トライアックは、2 組のサイリスタ (PNP と NPN の組) を逆向きに並べ、負のゲート電流をもう一方の組へ送るモデルで、
点ける電流 約 1.3 mA・保持電流は資料の最大値の内側に寄せた仮定。実測ではない。VR (0〜10 kΩ) と周波数 (50・60 Hz) を振った。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| α (50 Hz、VR 0 / 2 k / 4 k / 6 k / 8 kΩ) | 表の値 | 26.6° / 43.8° / 58.3° / 73.3° / 92.6° | 本文の値は LTspice の読み |
| α (60 Hz、同じ VR) | 表の値 | 28.7° / 47.4° / 63.3° / 79.9° / 103.6° | 本文の値は LTspice の読み |
| VR 9 kΩ / 10 kΩ | 片側だけ / 点かない | 負の半周期だけ点く / 点かない (ゲートの電流 1.1 mA) | 合う |
| 負荷のピークの電流 | 約 77 mA | 73.5 mA | 合う (TR1 の 0.8 V のぶん小さい) |
| ON の間の MT2 の電圧 | 約 0.8 V | 0.79 V | 合う |
| ゲートの電流のピーク | I<sub>GT</sub> に届く所で点く | 1.23 mA | 合う (モデルの I<sub>GT</sub> の近く) |
| 図3 の Math の RMS (理想) | 9.9 V | (理想の式の値) | LTspice の 9.6 V と 0.3 V の差は TR1 の降下 |

</details>

## 出典

自作。

参考: [トライアック (Wikipedia)](https://ja.wikipedia.org/wiki/トライアック)、[Phase-fired controller (Wikipedia)](https://en.wikipedia.org/wiki/Phase-fired_controller)、[Littelfuse Z0103MN/Z0107MN/Z0109MN のデータシート](https://www.farnell.com/datasheets/2240175.pdf)
