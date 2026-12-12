---
book: denken
chapter: 13
id: 13-3
title: 絶縁抵抗の測定の原理 — 高い抵抗を µA で
tier: 200
source: 自作 (法令は e-Gov 法令検索)
board: BB
---

# 13-3 絶縁抵抗の測定の原理 — 高い抵抗を µA で

**これは 5 V と抵抗で作ったモデルで、考え方を確かめるためのもの。** 実物の絶縁抵抗計 (メガー) は数百 V の直流を掛ける。
ここでは AD の波形発生器の 5 V だけを使う。

電線と大地の間の絶縁は、完全な絶縁ではなく、MΩ (メガオーム) の単位の高い抵抗である。絶縁抵抗計は、電線 (L 端子) と大地 (E 端子) の間に
直流の電圧を掛け、流れるわずかな電流 (µA (マイクロアンペア) の単位) を測って R = V ÷ I を目盛にする。高い抵抗を測るときに困るのは 2 つ:

- 絶縁物の**表面**を伝う漏れ電流が読みに混ざる。絶縁抵抗計の**保護端子 (G、ガード)** は、表面の電流を計器を通さずに電源へ返す
- 電線には大地との間に**静電容量**があり、電圧を掛けた直後は充電電流が流れる。落ち着くまで待ってから読む

絶縁物の中を通る抵抗 R_V を 1 MΩ、表面の漏れの道を R_s1 + R_s2 (1 MΩ + 1 MΩ)、電線の静電容量を C1 (100 nF) でモデルにし、
10 kΩ (キロオーム) の R_S の電圧を AD の CH1 で読んで電流にする。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| I = V_CH1 ÷ (R_S ∥ R_in) | E 端子から戻る電流。R_in は CH1 の入力抵抗 1 MΩ。R_S ∥ R_in = 9.90 kΩ |
| R_読み = V ÷ I | 絶縁抵抗計の目盛。V は掛けた電圧 (5 V) |
| 保護なし: R_読み ≈ R_V ∥ (R_s1 + R_s2) | 表面の漏れが並列に入り、低く読む |
| 保護あり: R_読み ≈ R_V | 表面の電流は G から電源へ戻り、計器を通らない |
| τ (タウ) = C1 × (R_S ∥ R_in ∥ …) ≈ 0.97 ms | 充電電流が減る時定数。5 τ を過ぎてから読む |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/13-regulations/circuit/03-insulation-resistance.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 絶縁抵抗の測定のモデル (L・E・G の 3 端子)
parts:
  V1: vsource 1,2 1,9 5 l=$\mathrm{W1}$
  C1: capacitor 5,2 5,6 100n
  RV: resistor 7.5,2 7.5,6 1M l=$\mathrm{R_V}$
  RS1: resistor 10,2 10,4 1M l=$\mathrm{R_{s1}}$
  RS2: resistor 10,4 10,6 1M l=$\mathrm{R_{s2}}$
  S1: switch 10,4 13,4
  RS: resistor 4,6 4,9 10k l=$\mathrm{R_S}$
  M1: voltmeter 2.5,6 2.5,9 l=$\mathrm{CH1}$
  G1: ground 1,9
wires:
  - 1,2 -- 5,2 -- 7.5,2 -- 10,2
  - 2.5,6 -- 4,6 -- 5,6 -- 7.5,6 -- 10,6
  - 13,4 -- 13,9
  - 1,9 -- 2.5,9 -- 4,9 -- 13,9
notes:
  - text 3,1.5 blue: L
  - text 8,6.5 blue: E
  - text 10.6,3.6 blue: G
style:
  standard: jis
  pitch: 1.2
```

</details>

- W1 は AD の波形発生器。表を取るときは DC 5 V、図3 の充電を見るときは 0→5 V の方形波 (10 Hz)
- L が電線の側、E が大地の側。R_V (1 MΩ) が絶縁物の中を通る抵抗、C1 (100 nF) が電線と大地の間の静電容量
- R_s1・R_s2 (1 MΩ ずつ) が表面の漏れの道。その途中の G が保護端子をつなぐ所 (実物は絶縁物の表面に巻いた裸線の輪)
- S1 を閉じる (G を GND へ) と保護が効く。ブレッドボードでは線を 1 本挿す・抜く
- R_S (10 kΩ) の電圧を CH1 で読む。1 µA が 9.90 mV。CH2 は W1 (L) を見る

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/13-regulations/breadboard/03-insulation-resistance.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery (保護の線を抜いた形)
board: half
parts:
  RV: resistor b4 b10 1M
  C1: capacitor/film d4 d10 100n
  RS: resistor b14 b20 10k
  RS1: resistor g4 g9 1M
  RS2: resistor i9 i14 1M
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [2+, W1, GND, 1+, 1-]
wires:
  - AD.2+ -- a2 yellow
  - c2 -- c4 yellow
  - AD.W1 -- a4 yellow
  - AD.GND -- -t7 black
  - e4 -- f4 yellow
  - c10 -- c14 green
  - AD.1+ -- a14 green
  - e14 -- f14 green
  - a20 -- -t20 black
  - AD.1- -- -t22 black
  - -t29 -- -b29 black
```

</details>

- 4 列が L。W1 を a4 に挿し、R_V (4〜10 列)、C1 (4〜10 列) を E の 10 列へ。CH2 (2+) は 2 列から黄色の線で 4 列へ渡す
- 10 列から緑の線で 14 列へ出し、R_S (14〜20 列) を GND のレールへ。14 列が CH1 (1+)
- 4 列から黄色の線で溝を渡り、下の段で R_s1 (4〜9 列)、R_s2 (9〜14 列)。9 列が G。14 列は緑の線で上の段の E とつながる
- **保護を効かせる段では、9 列 (j9) から下の GND のレールへ線を 1 本挿す** (S1 を閉じる)。上と下の GND のレールは 29 列でつなぐ
- 1 MΩ の抵抗の脚を指でつまむと、指の抵抗 (数 MΩ) が並列に入って読みが変わる。測る間は触らない

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R_V | 抵抗 1/4 W | 1 MΩ (絶縁物の中の抵抗のモデル) |
| R_s1・R_s2 | 抵抗 1/4 W | 1 MΩ を 2 本 (表面の漏れのモデル) |
| C1 | フィルムコンデンサ | 100 nF (104、電線と大地の間の静電容量のモデル) |
| R_S | 抵抗 1/4 W | 10 kΩ (±1 % の金属皮膜。電流を読む) |
| — | 電源 | AD の W1 (DC 5 V。流れるのは 10 µA 以下、充電の山で 0.5 mA) |

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | 表: W1 = DC、5 V。図3: W1 = Square、10 Hz、Amplitude 2.5 V、Offset 2.5 V (0〜5 V) |
| Scope | CH1 = E (R_S の電圧)。表は 20 mV/div、図3 は 1 V/div。CH2 = L、2 V/div。表は Average を 16 回 |
| Measure | 表: CH1 の Average。図3: カーソルで 1 ms と 10 ms の CH1 |

CH1 は先に W1 を 0 V にして Average を読み、以後の読みから引く (AD3 のオシロのずれは ±10 mV で、読みの 49 mV に比べて大きい)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/13-regulations/scope/03-insulation-resistance.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 電圧を掛けた直後は C1 の充電電流が流れる — 1 ms では読みが大きすぎ、10 ms で落ち着く
time: 2ms/div
trigger: ch2 rising 2.5V at -4div
ch1: {wave: "= step(t) * (48.54mV + 4.951V * exp(-t/0.9709ms))", range: 1V/div, position: -3div}
ch2: {wave: = 5V * step(t), range: 2V/div, position: -3div}
cursors: [1ms, 10ms]
measure: [vmax]
```

</details>

電圧を掛けた瞬間、C1 は電荷を持たないので、E は L と同じだけ跳び上がる (CH1 が 5 V)。C1 が充電されるにつれて
τ ≈ 0.97 ms で下がり、10 ms (約 10 τ) で 48.7 mV に落ち着く。1 ms で読むと 1.82 V で、絶縁抵抗を 27 kΩ と読んでしまう。

### オシロスコープと信号発生器

CH1・CH2 とも GND 基準なので、汎用のオシロなら先端を E (14 列) と L (4 列) に、グランドクリップを GND のレールに当てる
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md))。汎用オシロの入力も 1 MΩ が多く、表はそのまま使える。
ただし 8 bit のオシロで 49 mV を読むと 1 目盛 (20 mV/div なら 0.6 mV) の粗さで ±1 % ほど。数字はテスターの 200 mV レンジ
(入力 10 MΩ。そのときは R_S ∥ 10 MΩ = 9.99 kΩ で割る) で読むとよい。FG は DC 5 V (オフセットだけの出力) にし、
出力の 50 Ω は 1 MΩ に比べて無視できる ([0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。

## 見るべき値

計算値。W1 = 5 V、10 ms 以上たってから読む。

| 状態 | CH1 (E の電圧) | 電流 I (÷ 9.90 kΩ) | R_読み = 5 V ÷ I | 本当の R_V |
| --- | --- | --- | --- | --- |
| 保護なし (S1 開) | 73.2 mV | 7.39 µA | 677 kΩ | 1 MΩ |
| 保護あり (S1 閉) | 48.5 mV | 4.90 µA | 1.02 MΩ | 1 MΩ |

分かること:

- **表面の漏れは、絶縁が悪いように見せる。** 保護なしでは R_V と表面の 2 MΩ の並列 (667 kΩ) に近い 677 kΩ と読む。
  保護の線で表面の電流を計器の外へ逃がすと、絶縁物そのものの 1 MΩ が読める。残る +2 % は、R_S の電圧 (49 mV) が R_s2 を通して
  G へ流す電流と、CH1 の入力の分
- **電圧を掛けてすぐは読まない。** 静電容量の充電電流で、最初は絶縁が悪く見える。実物では電線が長いほど容量が大きく、
  絶縁物の誘電吸収もあって、落ち着くまで数秒〜数十秒かかる。読みが落ち着いてから記録する
- 高い抵抗を測るには、**電圧を上げて電流を読める大きさにする**。1 MΩ に 5 V で 5 µA。実物の 500 V なら、100 MΩ でも 5 µA になる。
  この題の 5 V・1 MΩ は、500 V・100 MΩ を 1/100 に縮めた形
- 法令の値: 電気設備に関する技術基準を定める省令 第 58 条は、低圧の電路の電線と大地の間などの絶縁抵抗を、使用電圧が 300 V 以下で
  対地電圧が 150 V 以下なら 0.1 MΩ 以上、300 V 以下のその他は 0.2 MΩ 以上、300 V を超えるものは 0.4 MΩ 以上と定める
  (e-Gov 法令検索で 2026-11-29 に確かめた)。100 V の電路で 0.1 MΩ なら漏れは 1 mA
- 漏電遮断器 (13-2) は使っている最中の漏れを見張り、絶縁抵抗の測定は電路を止めて絶縁そのものを調べる

## LTspice での確かめ

`sim/03-insulation-resistance.cir` で、W1 を 0→5 V の方形波 (10 Hz) にした過渡解析を、保護なしと保護ありの 2 つの回路で行った。
CH1 の入力は 1 MΩ の抵抗。表の値は 49 ms 後 (立ち上がりから) の値。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 保護なしの CH1 | 73.2 mV | 73.17 mV | 合う |
| 保護ありの CH1 | 48.5 mV | 48.54 mV | 合う |
| 立ち上がりの直後 | 5 V (4.99 V) | 4.997 V | 合う |
| 1 ms 後 / 10 ms 後 | 1.82 V / 48.7 mV | 1.818 V / 48.72 mV | 合う |
| R_読み (算術) | 677 kΩ / 1.02 MΩ | 5 ÷ (73.17 mV ÷ 9.901 kΩ) = 677 k、5 ÷ (48.54 ÷ 9.901) = 1.020 M | 合う |
| τ (算術) | 0.97 ms | 100 nF × (10 k ∥ 1 M ∥ 1 M ∥ 1 M) = 0.971 ms | 合う |

</details>

## 出典

自作。絶縁抵抗の値は
[電気設備に関する技術基準を定める省令](https://laws.e-gov.go.jp/law/409M50000400052) 第 58 条 (e-Gov 法令検索、2026-11-29 に確認)。

参考: [絶縁抵抗計 (Wikipedia)](https://ja.wikipedia.org/wiki/絶縁抵抗計)、[絶縁抵抗 (Wikipedia)](https://ja.wikipedia.org/wiki/絶縁抵抗)
