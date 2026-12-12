---
book: nanovna
chapter: 7
id: 7-3
title: ホイップ (430 MHz) の共振
tier: 50
source: 自作
board: —
device: H4
---

# 7-3 ホイップ (430 MHz) の共振

430 MHz 帯用の 1/4 波長ホイップ (グラウンドプレーン) を共振させる。
考え方はダイポール (7-2) と同じだが、給電点インピーダンスが低く (約 36 Ω (オーム))、
波長が短い分エレメントのわずかな長さの違いが効きやすい。

## この実験で確かめる式

1/4 波長の共振長は **l ≈ 71.5 / f[MHz] [m]**。430 MHz なら約 16.6 cm。
理想的なグラウンドプレーン (ラジアルが給電点に直角) の給電点インピーダンスは
理論値で**約 36 Ω**。ダイポール (70 Ω) よりだいぶ低い。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/07-antennas/circuit/03-whip-430mhz.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 ホイップの給電点 (直列 RLC の等価回路)
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 6,2 36
  L1: inductor 6,2 8,2 80n
  C1: capacitor 8,2 10,2 1.75p
  G1: ground 2,3
  G2: ground 10,3
wires:
  - J1.1 -- 4,2
  - 10,2 -- 10,3
  - J1.2 -- 2,3
```

</details>

- R1 = 36 Ω が放射抵抗。L1・C1 は自分の共振が 425 MHz (**やや長すぎる状態**) に
  なるよう選んだ

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

この題は実体配線図を付けない — アンテナ本体を測る題で、基板に載せる回路が無い。

| 項目 | 値 |
| --- | --- |
| 範囲 | 400 MHz〜460 MHz |
| 点数 | 121 |
| 校正 | SOLT |
| 表示 | S11 の Smith チャート、SWR |

**電波が出る**: アンテナをつないで掃引すると、NanoVNA の出力がそのまま電波になる。
免許の要らない微弱無線局の上限は、3 m の距離で 500 µV/m (マイクロボルト毎メートル、322 MHz 以下)・35 µV/m
(322 MHz〜10 GHz) (電波法施行規則 第 6 条)。1 mW に満たない出力 (0-3) でもアンテナから
出ればこれを超えうるので、**掃引は測る間だけにし、つないだまま掃引を続けない**。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/07-antennas/vna/03-whip-430mhz.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 400M-460M 121
title: 図2 やや長いホイップ — 共振は 425 MHz、430 MHz では +jX (誘導性)
dut:
  - series R 36
  - series L 80n
  - series C 1.75p
  - short
traces:
  - S11 smith
  - S11 swr
markers:
  - 425M
  - 430M
```

</details>

- 自分の共振 (425 MHz) は Smith の実軸上 (r = 0.72、36 Ω)。430 MHz では
  わずかに +jX 側 (誘導性) にずれる — まだ少し長い
- SWR は 425 MHz で最小 1.39、430 MHz で 1.41。ダイポールより変化が急
  (波長が短いので同じ mm の違いでも角度の変化が大きい)

## 見るべき値

計算値。R = 36 Ω 固定、L = 80 nH 固定で C を動かし、共振周波数の違いを見る。

| 状態 | 自分の共振 | 430 MHz での Z | 430 MHz での SWR |
| --- | --- | --- | --- |
| やや長い (このまま) | 425 MHz | 36 + j4.6 Ω | 1.41 |
| ちょうど良い | 430 MHz | 36 + j0 Ω | 1.39 |
| やや短い | 435 MHz | 36 − j5.0 Ω | 1.42 (符号が反対) |

- 430 MHz 帯は波長が短いので、**1 mm 単位の切り詰めが数 MHz 動く**。
  ダイポール (7-2、144 MHz) より慎重に少しずつ切る
- 共振がぴったり合っても SWR は 1.39 までしか下がらない (36 Ω vs 50 Ω の差)。
  実用ではこのまま使うことが多いが、詰めるなら 7-4 の L 型整合

## LTspice での確かめ

`sim/03-whip-430mhz.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図2 | 425 MHz | SWR | 1.39 | 1.39 | 合う |
| 図2 | 430 MHz | SWR | 1.41 | 1.41 | 合う |

</details>

2 点すべて図の読み値と合う。

## 出典

自作。1/4 波長グラウンドプレーンの共振長の概算式、給電点インピーダンス約 36 Ω は
アンテナ工学の教科書に載る標準的な値。
微弱無線局の電界強度の上限 (距離 3 m で 322 MHz 以下は 500 µV/m、322 MHz〜10 GHz は 35 µV/m) は
[電波法施行規則 第 6 条第 1 項第 1 号](https://laws.e-gov.go.jp/law/325M50080000014) による。
