---
book: circuits
chapter: 8
id: 8-8
title: ホール素子 (磁石)
tier: 100
source: 自作
board: BB
---

# 8-8 ホール素子 (磁石)

磁石を近づけると LED が点く回路を作る。
ホール素子は、磁界の強さを電圧に変える部品。A3144 のような**ホールスイッチ IC** は、
ホール素子に増幅器と比較器を足して、磁石を近づけると中で ON/OFF が切り替わるところまで仕上げてある。
そのため、8-1 の CdS のような分圧回路が要らない。8-5 の光による遮光検出の、磁気版だ。
ドアの開閉や、モータの回転の検出に使われる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/08-sensors/circuit/08-hall-sensor.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 磁石を近づけると LED が点く
parts:
  VCC: vcc 2,3 5V
  U1:
    type: ic3
    model: A3144
    at: 4,4
    label: A3144
    pins: [VCC, GND, OUT]
  G1: ground 4,5
  VCC: vcc 5,2 5V
  R1: resistor 5,2 7,2 330
  D1: led 7,2 7,4
wires:
  - 2,3 |- U1.VCC
  - U1.GND -- 4,5
  - 7,4 -- U1.OUT
style:
  grid: on
  pitch: 1.2
```

</details>

- A3144 の OUT はオープンコレクタで、負論理 (検知したときに L になる) だ。
  オープンコレクタは、出力が中のトランジスタのコレクタそのもので、GND に落とすか、何もつながっていない状態
  (ハイインピーダンス) のどちらかになる出力をいう。磁石の S 極を表の面 (型番の印字のある面) に近づけると、
  中のトランジスタが ON になって OUT を GND に落とす。磁石が無いと、OUT は浮いたままになる
- OUT が浮いているだけでは何も起きないので、+5 V → R1 → D1 → OUT という
  電流の道を作ってある。磁石が無いときは、OUT がハイインピーダンスで電流は
  流れず、消灯している。磁石が近づくと OUT が GND に落ち、R1・D1 を通って電流が
  流れて点灯する
- 磁石の向きが大事。A3144 は S 極が表の面に向いたときだけ反応し、
  N 極や、面と平行な向きでは反応しない品が多い

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/08-sensors/breadboard/08-hall-sensor.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 A3144 と LED を組む
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies)
    pins: [V+, GND]
  U1: ic3 b8(VCC) b9(GND) b10(OUT) A3144
  R1: resistor b13 b17 330
  D1: led e17(A) e10(K) red i=8.5mA vf=2.0V
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - +t8 -- a8 red
  - -t9 -- a9 black
  - +t13 -- a13 red
```

</details>

- 5 V の電源は Analog Discovery 3 (AD3) の Supplies の V+ (WaveForms で 5 V にして出力を入れる)。V+ を上の + レール、GND を上の − レールへつなぎ、下のレールは使わない
- U1 (A3144、UA = TO-92 より小さい 3 ピン) は、型番の印字のある面 (表) を手前にして左から VCC・GND・OUT。8・9・10 列に挿し、VCC (8 列) は赤の線で + レール、GND (9 列) は黒の線で − レールへ短く引く
- R1 (13→17 列) の左端 (13 列) は赤の線で + レールへ。右端 (17 列) が D1 のアノード、D1 のカソード (10 列) が U1 の OUT と同じ列なので、図1 の OUT につながる。磁石はブレッドボードの外にあるので描かない
- 電流は、D1 が点いているとき約 8.5 mA、A3144 自身の電源電流は数 mA (データシートの目安)。合計しても USB 給電の AD3 の Supplies の目安 (2 レールで 1 W、5 V で 200 mA) と、ブレッドボードの 500 mA の内側に収まる

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| U1 | ホールスイッチ IC (A3144、UA パッケージ) | 動作点 (B<sub>op</sub>) 目安 90〜175 G、復帰点 (B<sub>rp</sub>) 目安 −25〜+25 G |
| R1 | 抵抗 | 330 Ω (オーム) |
| D1 | LED (赤) | V<sub>F</sub> ≈ 2.0 V |
| — | 電源 | 5 V (AD3 の Supplies の V+。約 8.5 mA と A3144 の電源電流) |
| — | 計器 | Analog Discovery 3 の Supplies (V+ = 5 V)。OUT の読みはテスター |

## 計器の設定

計器は Analog Discovery 3 の Supplies (V+ = 5 V) だけを使い、OUT の電圧はテスターで読む。この題はオシロの図を付けない — 見るのは磁石を近づけたときの OUT の 2 つの電圧 (磁石が無いときと ON のとき) という、時間で変わらない量だけで、テスターの読み値で足りるため。

## 見るべき値

表の値は計算値か、データシートの代表値。ガウス (G) は磁束密度の単位で、1 mT = 10 G。
OUT の電圧は、テスターの DC 電圧レンジで OUT と GND の間を測る (磁石が無いときは LED を通して約 3 V が見える)。

| 磁石との距離 | 表面の磁束密度 (目安) | U1 の OUT | D1 |
| --- | --- | --- | --- |
| 遠い (磁束密度 30 G 以下) | 動作点未満 | ハイインピーダンス | 消灯 |
| 動作点付近 (90〜175 G) | ここで ON に切り替わる | GND (約 0.2 V 以下、飽和時) | 点灯し始める |
| 近い (磁束密度 300 G 以上) | 動作点を十分超える | GND | しっかり点灯 |
| いったん ON にしてから遠ざける | 復帰点 (動作点より低い) まで下がらないと OFF に戻らない | — | ヒステリシス (4-8 で見た)。動作点付近で ON/OFF を細かく繰り返す (チャタリング) のを防ぐ仕掛け |
| D1 の電流 (ON のとき) | 約 8.5 mA (= (5 − 2.0 − 0.2) / 330 Ω) | — | 計算値 |

## LTspice での確かめ

A3144 の内部 (ホール素子とヒステリシス) は SPICE の対象外で、OUT のオープンコレクタを「0.2 V の電圧源 (磁石あり) / 開放 (なし)」に置いて `sim/08-hall-sensor.cir` で LED の側だけ解いた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| D1 の電流 (ON のとき) | 約 8.5 mA | 8.5 mA | 合う |
| D1 の電流 (OFF のとき) | 0 (消灯) | 0 | 合う |

</details>

動作点・復帰点 (ガウス) はデータシートの値で、SPICE では確かめられない。

## 出典

自作。

参考: [ホール効果 (Wikipedia)](https://ja.wikipedia.org/wiki/ホール効果)、[Hall-effect sensor (Wikipedia)](https://en.wikipedia.org/wiki/Hall-effect_sensor)
