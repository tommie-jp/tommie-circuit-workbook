---
book: circuits
chapter: 1
id: 1-12
title: 保護素子 — ヒューズ・PTC・バリスタ
tier: 200
source: 自作
board: BB
---

# 1-12 保護素子 — ヒューズ・PTC・バリスタ

回路の故障 (部品の短絡、配線の間違い) や外からの電圧の山 (サージ) から、電源や配線を守る部品が 3 つある。

| 部品 | 何に効くか | どう働くか | 戻るか |
| --- | --- | --- | --- |
| **ヒューズ** | 電流が多すぎる | 中の細い金属線が自分の熱で溶けて切れる | 戻らない (取り替える) |
| **PTC (ポリスイッチ、リセッタブルヒューズ)** | 電流が多すぎる | 電流で温まると、ある温度で抵抗が急に数桁に増え (**正の温度係数**、1-16 の電球の極端な形)、電流を絞る | 電流を切って冷ますと戻る |
| **バリスタ** | 電圧が高すぎる | ある電圧 (バリスタ電圧) を超えると急に電流を通し、線の電圧をそこで押さえる | 戻る (大きな山を何度も受けると劣化する) |

ヒューズと PTC は線に**直列**に、バリスタは線と GND の間に**並列**に入れる。この題では 5 V の線に 3 つを入れ、
22 Ω (オーム) の負荷で過電流を起こして、ヒューズが切れるようすと PTC が電流を絞るようすを測る。バリスタは 5 V では何もしない (電流を通さない) ことを確かめ、
サージを押さえる働きは LTspice で見る (ブレッドボードの範囲の 20 V を超える電圧が要るため)。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/circuit/12-protection-devices.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 5 V の線にヒューズ F1・PTC1 (直列) とバリスタ VR1 (並列)。RL 22 Ω で過電流にする
parts:
  VCC: vcc 2,2 5V
  SW1: button 2,2 4,2
  F1: fuse 4,2 6,2 50mA
  PTC1: thermistor-ptc 7,2 9,2 MF-R005
  VR1: varistor 6.5,3 6.5,5
  G1: ground 6.5,5
  RL: resistor 10,3 10,5 22
  G2: ground 10,5
  M1: voltmeter 12,3 12,5 l=$\mathrm{CH1}$
  G3: ground 12,5
wires:
  - 6,2 -- 6.5,2
  - 6.5,2 -- 7,2
  - 6.5,2 -- 6.5,3
  - 9,2 -- 10,2
  - 10,2 -- 10,3
  - 10,2 -- 12,2
  - 12,2 -- 12,3
style:
  grid: on
  pitch: 1.2
```

</details>

電源は 5 V の USB の AC アダプタ (0.5 A 以上)。`SW1` を押している間だけ負荷 `RL` に電流が流れ、CH1 で `RL` の電圧 (÷ 22 Ω で電流) を見る。

- **PTC1** (Bourns MF-R005): データシートでは、切れずに流し続けられる電流 I<sub>hold</sub> が 50 mA、必ず切れる電流 I<sub>trip</sub> が 100 mA (23 °C)、
  冷えたときの抵抗 7.3〜11.1 Ω、切れているときの消費電力 0.22 W (典型)、0.5 A を流すと 5 s 以内に切れる
- **SW1 を押した瞬間**: PTC を 9.2 Ω (範囲の真ん中) とすると、電流は 5 V / (22 + 9.2) Ω = **160 mA** で、I<sub>trip</sub> の 1.6 倍。`RL` は **3.5 V**
- **PTC が切れた後**: PTC は自分を温めておく 0.22 W を保つ所で釣り合う。I × (5 V − 22 Ω × I) = 0.22 W を解くと I = **60 mA**、`RL` は **1.3 V**、PTC には 3.7 V
  (このとき PTC の抵抗は 62 Ω)。**5 V の回路では、PTC は電流を 0 まで絞れず、数十 mA は流れ続ける**。電圧の高い回路ほど、切れたときの電流は小さい (0.22 W ÷ 電圧)
- **F1** (速断形 50 mA): 160 mA は定格の 3 倍あまり。速断形はこのくらいで 1 秒前後 (目安。品のデータシートの時間と電流の表で確かめる) で切れ、電流は 0 になる
- **VR1** (バリスタ電圧 22 V 前後の品): 5 V はバリスタ電圧よりずっと低いので、電流はほとんど流れない (5 V の線を引っ張らない)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/breadboard/12-protection-devices.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 SW1 から F1・PTC1・RL へ。VR1 は F1 の後ろから GND
board: half
parts:
  J1: usb-c/female e3 e4 e5 e6
  SW1: button @ e9
  F1: fuse h11 h15 50mA
  PTC1: thermistor-ptc i15 i19 MF-R005 cap=above
  VR1: varistor j15 -b15
  RL: resistor h19 h25 22
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (Scope のみ)
    pins: [1+, 1-]
wires:
  - a3 -- -t3 black
  - a6 -- +t6 red
  - +t9 -- a9 red
  - -t29 -- -b29 black
  - AD.1+ -- j19 orange
  - j25 -- -b25 black
  - AD.1- -- -b27 black
```

</details>

1-16 と同じく、USB-C の受け口の基板 `J1` の VBUS (列 6) を上の + レールへ、GND (列 3) を上の − レールへ。`SW1` の上の列 9 を + レールへつなぎ、押すと下のブロックの列 11 に 5 V が来る。

- 下のブロックで、`F1` (ヒューズ) は列 11 から列 15、`PTC1` は列 15 から列 19、`RL` は列 19 から列 25、列 25 を下の − レールへ。上下の − レールは列 29 でつなぐ
- `VR1` は列 15 (F1 の後ろ) から下の − レールへ縦に挿す
- CH1 の 1+ は列 19 (`RL` の上)、1− は GND
- **PTC を試すとき**は `F1` を抜いて列 11 と列 15 を線でつなぐ。**ヒューズを試すとき**は `PTC1` を抜いて列 15 と列 19 を線でつなぐ (切れたヒューズは取り替える)

160 mA はブレッドボードの 1 穴の定常 200 mA 以下。`RL` には 3.5 V × 160 mA = 0.56 W がかかるので 2 W の品を使う (定格の半分以下)。
ヒューズを試すときは 5 V ÷ 22 Ω ≈ 230 mA (約 1.1 W) が流れ、USB 給電の Supplies の目安 (2 レールで 1 W、5 V で 200 mA) を超えるので、電源は USB の AC アダプタにした。AD3 は Scope だけを使う。

## 計器の設定

計器は AD3 の Scope。PTC が切れるまでの数秒〜十数秒の変化を撮るので、時間を長くして記録計のように使う。

| 項目 | 値 |
| --- | --- |
| Scope CH1 (RL の電圧) | DC、500 mV/div、Position −3.5 div |
| 時間 | 2 s/div (画面 20 s)、トリガの点を左端に |
| トリガ | CH1 の立ち上がり、1 V、Single。SW1 を押したまま 20 s 待つ |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/scope/12-protection-devices.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 PTC1 が切れるようす — RL の電圧が 3.5 V から 1.3 V へ (切れる時刻 8 s は目安)
time: 2s/div
trigger: ch1 rising 1V at -5div
ch1: {wave: = step(t) * (1.31V + 2.22V / (1 + exp((t - 8s) / 0.6s))), range: 500mV/div, position: -3.5div}
cursors: [1s, 15s]
measure: [vmax]
```

</details>

図3 の X1 (押した直後) は 3.5 V (160 mA)、X2 (切れた後) は 1.3 V (60 mA)。切れるまでの時間は電流と周りの温度で大きく変わる。
データシートが約束するのは 0.5 A で 5 s 以内で、160 mA ではそれより長い (図の 8 s は形を見せるための目安)。
SW1 を離して 1 分ほど冷ますと、PTC はもとの 10 Ω 前後に戻り、もう一度押すと同じことが起きる。ヒューズでは、CH1 が 3.5 V から 0 V へ落ちたまま戻らない。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| F1 | ヒューズ (速断形、ガラス管 5×20 mm とヒューズホルダ、かリード付き) | 50 mA |
| PTC1 | PTC (ポリスイッチ) | Bourns MF-R005 (I<sub>hold</sub> 50 mA・I<sub>trip</sub> 100 mA) |
| VR1 | バリスタ (ディスク形) | バリスタ電圧 22 V 前後の品 |
| RL | 抵抗 (2 W) | 22 Ω (負荷。0.56 W かかる) |
| SW1 | タクトスイッチ | 1 個 |
| J1 | USB-C の受け口の DIP 化基板 | 1 個 |
| — | 電源 | 5 V の USB の AC アダプタ (0.5 A 以上)。160 mA が AD3 の Supplies を超えるため |

## 見るべき値

| 測る所 | 期待する値 (計算値) | 分かること |
| --- | --- | --- |
| PTC1 の冷えた抵抗 (テスター、回路から外して) | 7.3〜11.1 Ω | データシートの範囲 |
| SW1 を押した直後の RL の電圧 (PTC のとき) | 約 3.5 V (160 mA) | I<sub>trip</sub> の 1.6 倍の過電流 |
| 切れた後の RL の電圧・PTC の電圧 | 約 1.3 V (60 mA)・約 3.7 V | 5 V では電流を 0 まで絞れない |
| SW1 を離して 1 分後、もう一度押した直後 | 約 3.5 V | PTC はもとに戻る |
| ヒューズのとき、押してからの RL の電圧 | 3.5 V → 0 V (1 秒前後、目安) | ヒューズは切れて戻らない |
| VR1 に流れる電流 (テスターの µA (マイクロアンペア) のレンジを VR1 に直列に) | ほぼ 0 | 5 V ではバリスタは何もしない |

**バリスタがサージを押さえる** (LTspice): 5 V の線に、内部抵抗 10 Ω の源から 1 ms だけ 60 V の山が来たとする。
バリスタが無ければ負荷 (22 Ω) には 60 × 22 / 32 = **41 V** がかかる。バリスタ電圧 22 V のバリスタがあると、山の間 1.9 A を GND へ流して、
負荷の電圧を **28 V** に押さえる。押さえた電圧はバリスタ電圧より高いので、バリスタは「守りたい部品の耐圧より少し低い」品を選び、ヒューズと組んで使う
(長い過電圧ではバリスタが熱くなり、手前のヒューズが切れて線を開く)。

## LTspice での確かめ

`sim/12-protection.cir` で、PTC を「冷えた 9.2 Ω」と「切れた後、0.22 W で釣り合う」の 2 つのモデルにして .op を解いた (どちらも仮定。データシートの典型値から作った)。
サージは `sim/12-protection-surge.cir` で、バリスタを「1 mA で 22 V、電流が電圧の 30 乗に比例する」行動モデル (仮定。品番の値ではない) にして .tran を回した。
ヒューズと PTC の切れる時間は、熱の作りがデータシートに無いので計算していない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 押した直後の電流・RL の電圧 | 160 mA・3.5 V | 160.2 mA・3.52 V | 合う |
| 切れた後の電流・RL・PTC | 60 mA・1.3 V・3.7 V | 59.7 mA・1.31 V・3.69 V | 合う |
| 5 V での VR1 の電流 | ほぼ 0 | 5 × 10<sup>−23</sup> A (モデル) | 合う (実物の漏れはこれより大きいが µA 以下が目安) |
| サージのときの負荷の電圧 (VR1 なし / あり) | 41 V / 28 V | 41.3 V / 28.3 V | 合う |
| サージのときの VR1 の電流 | 1.9 A | 1.89 A | 合う |

</details>

## 出典

自作。

参考: [MF-R シリーズ データシート (Bourns)](https://www.bourns.com/docs/Product-Datasheets/mfr.pdf)、[ヒューズ (Wikipedia)](https://ja.wikipedia.org/wiki/ヒューズ)、[Resettable fuse (Wikipedia)](https://en.wikipedia.org/wiki/Resettable_fuse)、[バリスタ (Wikipedia)](https://ja.wikipedia.org/wiki/バリスタ)
