---
book: analog-discovery
chapter: 8
id: 8-6
title: レールの GND インピーダンス
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 8-6 レールの GND インピーダンス

これまでの実験は「GND レールはどこでも 0 V」という前提で AD の GND を
好きな所に挿していた。ここではその前提を疑い、**同じ GND レールの 2 点**の
間に実際に電位差が出るかを測る。2-4 の差動電流測定と同じやり方で、レールに
電流を流しながらその区間の両端を差動入力で見る。

ブレッドボードの目安 (3 MHz 以下) の根拠を測る章なので、この題はわざと 3 MHz を超える 10 MHz を流す。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/08-breadboard-limits/circuit/06-rail-impedance.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 GND レールに電流を流し、区間の電位差を見る
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 2-, 2+, 1-, W1, 1+]
  R1: resistor 3,3 6,3 150
  Zrail: inductor 9,3 12,3 23n l=$\mathrm{Z_{rail}}$
  G1: ground 14,3
wires:
  - AD.W1 -| 3,3
  - AD.1+ -| 3,3
  - AD.1- -| 6,3
  - 6,3 -- 9,3
  - AD.2+ -| 9,3
  - AD.2- -| 12,3
  - 12,3 -- 14,3
  - AD.GND -| 14,3
```

</details>

- R1 (150 Ω (オーム)) が電流を決める基準抵抗 (6-1〜6-3・8-3 と同じ考え方)
- Z<sub>rail</sub> は**部品ではない**。GND レールの、電流の折り返し点までの区間
  (12 穴ぶん、約 3 cm) を、8-3 と同じ経験式で見積もった等価インダクタンスとして
  描いている。抵抗成分 (接点や金属帯自体の抵抗) は無視できるほど小さいと仮定
  (仮定)
- CH1 (1+/1−) が R1 の両端で電流を、CH2 (2+/2−) が Z<sub>rail</sub> の両端 —
  **本来どちらも「GND」であるはずの 2 点間**の電位差を測る

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/08-breadboard-limits/breadboard/06-rail-impedance.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  R1: resistor c5 c10 150
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [1+, W1, 1-, 2+, 2-, GND]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 white
  - AD.1- -- b10 black
  - a10 -- -t10 black
  - AD.2+ -- -t11 gray
  - AD.2- -- -t23 black
  - AD.GND -- -t24 black
```

</details>

- R1 の先 (10 列) を黒いジャンパ (`a10 -- -t10`) で上の − レール (−t、青い線) に
  落とす。ここが電流がレールへ流れ込む点。1− は R1 の先 (b10) に挿し、CH1 で
  R1 の両端 (電流) を見る
- AD.GND はレールの**遠い端** (24 列) に挿す。ここが電流の戻り先なので、
  電流は −t の 10 列から 24 列へ向かってレールを流れる
- CH2 はその流れの途中を挟む: 2+ を流れ込む点のすぐ隣 (−t11)、2− を戻り先の
  手前 (−t23) に挿す。この間、12 穴ぶん (約 3 cm) がレールの測る区間。
  **AD.GND を流れ込む点より手前 (たとえば 3 列) に挿すと、電流は 10 列から
  3 列へ流れ、11〜23 列には流れない** (電位差が出ず、何も測れない)
- 回路図の Z<sub>rail</sub> はこの −t の 11〜23 列の区間。実体配線図では −t 全体が
  1 つのネットに見えるが、それがこの題で疑う「GND はどこでも 0 V」という見方

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、振幅 1 V。1 MHz と 10 MHz の 2 点 |
| Scope | CH1 = R1 の両端 (電流)、CH2 = レール区間の両端 (電位差)。どちらも Amplitude と位相を測定 |

Wavegen の DC 電流の上限 (AD3 は 30 mA が波形を歪めずに出せる最大値) に対して、
I ≈ 1 V / 150 Ω ≈ 6.7 mA と余裕を持たせてある。

10 MHz は AD3 の 2×15 ヘッダ直の帯域 (Scope・Wavegen とも 9 MHz @ −3 dB) を超えるので、
**BNC アダプタ**を付ける (Scope は 30+ MHz、Wavegen は 12 MHz @ −3 dB)。CH1 と CH2 は
同じ帯域で読むので、比 (電流に対する電位差) を読む限り帯域の影響は小さいが、Wavegen の
振幅は 10 MHz で少し下がる (その値は仕様に無く、**未確認**)。

## 見るべき値

計算値。レール区間 (12 穴、約 3 cm) を AWG22 相当の線とみなした経験式の
インダクタンス ≒ 23 nH (**仮定** — 実際は幅の広い金属帯なので、これより
小さい可能性が高い。上限の目安として使う)。抵抗成分は無視。

| 周波数 | 電流 (CH1 から) | レール区間の電位差 (CH2) | 分かること |
| --- | --- | --- | --- |
| 1 MHz | 6.67 mA | 約 0.96 mV | 低い周波数ではほぼ無視できる |
| 10 MHz | 6.67 mA | **約 9.6 mV** | 「同じ GND」の 2 点に 1 桁 mV の電位差 |

10 MHz のときの画面。CH2 は CH1 の 1/100 しか振れないので、V/div を別にした。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/08-breadboard-limits/scope/06-rail-impedance.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 10 MHz でレール区間 (CH2) に 19 mVpp が出て、電流 (CH1) より 90° 進む
time: 50ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 10MHz 1V, range: 500mV/div}
ch2: {wave: sine 10MHz 9.64mV phase 90deg, range: 5mV/div}
measure: [vpp, freq, phase]
```

</details>

CH1 の 1 V<sub>p</sub> を 150 Ω で割ると電流 6.67 mA、CH2 の Vpp の半分 9.6 mV がレールの電位差。

**GND レールは理想的な 0 Ω の導体ではない。** ここでは意図的に電流を流して
確かめたが、実際の回路でも、電源のスイッチングノイズ (8-12) やデジタル回路の
消費電流の変化がレールに流れ込むたびに、同じことが起きている —
**GND レールを共有する 2 つの回路の間で、片方の電流の変化がもう片方の
「GND」に紛れ込む**。これが 8-9 (デカップリングの置き場所) や
8-10 (1 点接地とループ) で問題になる現象の入口。

## LTspice での確かめ (対象外)

経験式と交流の算術で確かめた。L (nH) = 0.2 × 30 × (ln(2 × 30 / 0.64) − 0.75) = 22.7 nH (23 nH)。10 MHz で XL = 1.45 Ω、電流 1 V / 150 Ω = 6.67 mA、電位差 6.67 mA × 1.45 Ω = 9.6 mV (Vpp 19 mV)、1 MHz で 0.96 mV。本文の値と合う (レールは幅のある金属帯なので実際はもっと小さい、という本文の注意のとおり)。

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)。
ジャンパ線のインダクタンスの経験式は 8-3 と同じもの (電線のインダクタンスに
関する一般的な近似式) をレール区間に当てはめた目安。
