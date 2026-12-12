---
book: denken
chapter: 0
id: 0-7
title: 電験の図記号と tommie-fence の記号の対応 — 1 枚の図に並べる
tier: 200
source: 自作
board: —
---

# 0-7 電験の図記号と tommie-fence の記号の対応 — 1 枚の図に並べる

電験三種の問題用紙の回路図は、現行の JIS C 0617 (IEC 60617 と同じ) の記号で描かれている。この本の回路図も同じ記号で描くため、
tommie-fence の circuit フェンスに `style:` の `standard: jis` を書いている (この冊の README の表)。
この題では、電験の図によく出る記号を 1 枚の図に並べ、記号の名前と、フェンスの `parts:` に書く種類の名前を対応させる。
自分で回路図を書き足すとき、問題の図をフェンスで描き直して確かめるときの早見表にする。

この題は組まない (記号の一覧)。実体配線図・Analog Discovery 3・オシロの図は付けない。

## この題で確かめること

| 決まり | 意味 |
| --- | --- |
| `standard: jis` | 抵抗は箱、コイルは半円の連なり、電圧と電流は矢。旧 JIS C 0301 (ギザギザの抵抗、巻線のコイル) ではない |
| 先に書いた番地が + 側 | 電池・電源・ダイオードの向きは、番地を書く順で決まる (逆向きの電源は番地を入れ替える。1-11 の E3) |
| `l=` は図に出る名前 | ネットの名前は ID のまま。電験の図の名前 (E・r・R<sub>L</sub>) は `l=$E$` `l=$\mathrm{R_L}$` と書く |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/00-tools/circuit/07-symbols.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 電験の図によく出る記号 (JIS C 0617 の形)。青が名前、黒が parts に書く種類
style:
  standard: jis
parts:
  R1: resistor 1.75,2 3.75,2
  R2: resistor-var 5.5,2 7.5,2
  L1: inductor 9.25,2 11.25,2
  C1: capacitor 13,2 15,2
  E1: battery 1.75,4.5 3.75,4.5
  V1: vsource 5.5,4.5 7.5,4.5
  V2: sine 9.25,4.5 11.25,4.5
  I1: isource 13,4.5 15,4.5
  S1: switch 1.75,7 3.75,7
  F1: fuse 5.5,7 7.5,7
  H1: lamp 9.25,7 11.25,7
  M1: motor 13,7 15,7
  M2: ohmmeter 1.75,9.5 3.75,9.5
  A1: ammeter 5.5,9.5 7.5,9.5
  V3: voltmeter 9.25,9.5 11.25,9.5
  W1: wattmeter 13,9.5 15,9.5
  G1: galvanometer 1.75,12 3.75,12
  D1: diode 5.5,12 7.5,12
  D2: zener 9.25,12 11.25,12
  D3: thyristor 13,12 15,12
  T1: transformer 2.75,15
  Q1: npn 6.5,15
  G2: ground 10.25,15
  C2: ecap 13,15 15,15
notes:
  - text 2.75,1.33 small blue center: 抵抗
  - text 2.75,2.78 small center: resistor
  - text 6.5,1.33 small blue center: 可変抵抗
  - text 6.5,2.78 small center: resistor-var
  - text 10.25,1.33 small blue center: コイル
  - text 10.25,2.78 small center: inductor
  - text 14,1.33 small blue center: コンデンサ
  - text 14,2.78 small center: capacitor
  - text 2.75,3.83 small blue center: 電池
  - text 2.75,5.28 small center: battery
  - text 6.5,3.83 small blue center: 直流電源
  - text 6.5,5.28 small center: vsource
  - text 10.25,3.83 small blue center: 交流電源
  - text 10.25,5.28 small center: sine
  - text 14,3.83 small blue center: 電流源
  - text 14,5.28 small center: isource
  - text 2.75,6.33 small blue center: スイッチ
  - text 2.75,7.78 small center: switch
  - text 6.5,6.33 small blue center: ヒューズ
  - text 6.5,7.78 small center: fuse
  - text 10.25,6.33 small blue center: 電球
  - text 10.25,7.78 small center: lamp
  - text 14,6.33 small blue center: 電動機
  - text 14,7.78 small center: motor
  - text 2.75,8.83 small blue center: 抵抗計
  - text 2.75,10.28 small center: ohmmeter
  - text 6.5,8.83 small blue center: 電流計
  - text 6.5,10.28 small center: ammeter
  - text 10.25,8.83 small blue center: 電圧計
  - text 10.25,10.28 small center: voltmeter
  - text 14,8.83 small blue center: 電力計
  - text 14,10.28 small center: wattmeter
  - text 2.75,11.33 small blue center: 検流計
  - text 2.75,12.78 small center: galvanometer
  - text 6.5,11.33 small blue center: ダイオード
  - text 6.5,12.78 small center: diode
  - text 10.25,11.33 small blue center: ツェナーダイオード
  - text 10.25,12.78 small center: zener
  - text 14,11.33 small blue center: サイリスタ
  - text 14,12.78 small center: thyristor
  - text 2.75,13.5 small blue center: 変圧器
  - text 2.75,16.6 small center: transformer
  - text 6.5,13.5 small blue center: トランジスタ (NPN)
  - text 6.5,16.6 small center: npn
  - text 10.25,13.5 small blue center: 接地
  - text 10.25,16.6 small center: ground
  - text 14,13.5 small blue center: 電解コンデンサ
  - text 14,16.6 small center: ecap
```

</details>

- 青い字が記号の名前、黒い字が `parts:` に書く種類。どれも `ID: 種類 番地 番地` の 1 行で置ける (変圧器・トランジスタは `ID: 種類 番地` の 1 つ、接地は 1 端子)
- 図の中の R<sub>1</sub>・E<sub>1</sub> は ID。値を書くと記号の脇に出る (`R1: resistor 1,1 3,1 1k` で 1 kΩ (キロオーム))
- 配線はしていない (記号を並べただけ)。そのため `check` は各記号のピンが「どこにもつながっていません」と言う

## 対応の表

| 電験の図の記号 | 種類 | 書き方の例 | 注 |
| --- | --- | --- | --- |
| 抵抗 | `resistor` | `R1: resistor 1,1 3,1 1k` | 素の数は Ω |
| 可変抵抗 | `resistor-var` | `R2: resistor-var 1,1 3,1 10k` | 3 端子のポテンショメータは `potentiometer` |
| コイル (インダクタ) | `inductor` | `L1: inductor 1,1 3,1 10m` | 値は接頭辞が要る (`10m` = 10 mH) |
| コンデンサ | `capacitor` | `C1: capacitor 1,1 1,3 1u` | 電解コンデンサは `ecap` (先の番地が +) |
| 電池・直流電源 | `battery` / `vsource` | `E1: battery 1,1 1,5 5` | 先の番地が + (長い線) |
| 交流電源 | `sine` | `V2: sine 1,1 1,5 l=$\mathrm{E_U}$` | 三相は 3 つ並べる (4-12) |
| 電流源 | `isource` | `I1: isource 1,1 1,3 1m` | 矢の向きは番地の順 |
| スイッチ・ヒューズ | `switch` / `fuse` | `S1: switch 1,1 3,1` | 押しボタンは `button` |
| 電球 | `lamp` | `H1: lamp 1,1 1,3` | 1-18 |
| 電動機 | `motor` | `M1: motor 1,1 3,1` | 丸に M |
| 電流計・電圧計・電力計 | `ammeter` / `voltmeter` / `wattmeter` | `A1: ammeter 1,1 3,1` | 電力計は丸に W の 2 端子。電験の図の電流コイルと電圧コイルの 4 端子ではない |
| 抵抗計・検流計 | `ohmmeter` / `galvanometer` | `G1: galvanometer 1,1 3,1` | ブリッジの平衡 (1-6) は検流計 |
| ダイオード・ツェナー・サイリスタ | `diode` / `zener` / `thyristor` | `D1: diode 1,1 3,1` | 先の番地がアノード |
| 変圧器 | `transformer` | `T1: transformer 5,3` | ピンは `A1` `A2` (一次) と `B1` `B2` (二次) |
| トランジスタ | `npn` / `pnp` | `Q1: npn 5,3` | ピンは `B` `C` `E` |
| 接地 | `ground` | `G1: ground 3,5` | ネットの名前は GND |

## 無い記号の描き方

| 電験の図の記号 | この本での描き方 | 使う題 |
| --- | --- | --- |
| 発電機 (丸に G) | 直流機は `motor` (丸に M) のまま描き、本文に「発電機として使う」と書く。交流発電機は起電力を `sine` で描く。`motor` に `l=$\mathrm{G}$` を書いても丸の中は M のままなので、字で取り違えないよう本文で断る | 9-2・4-12 |
| 三相の機器 (3 端子の発電機・電動機) | `type: device` の箱に `pins: [U, V, W]` | 4 章・9 章 |
| 貫通形の変流器 (CT)・零相変流器 | `transformer` で描き、本文に「電線が輪を通る」と書く | 13-2 |
| タップ付きの巻線 (単巻変圧器) | `inductor` を 2 つ直列にし、間をタップにする | 8 章 |
| 熱電対・電極・ペルチェ素子 | `type: device` の 2 ピンの箱 | 11 章・13-4 |

分かること:

- 記号の形は規格の名前 (`standard:`) で決まり、種類の名前は同じ。`standard: jis` を外すと、同じ `resistor` がギザギザで描かれる
- 電験の図の計器は「丸に字」で、測り方 (この本では AD3 の Scope と Math) とは別。図は試験と同じ記号で描き、本文に AD3 での測り方を書く
- 記号が無いものは、似た記号か `device` の箱で描き、本文に一言書く。記号の見た目だけで読ませない

## LTspice での確かめ (対象外)

この題は記号の一覧で、計算する量が無い。図は `check` で読めることと、PNG で記号と名前が並ぶことだけを確かめた。

## 出典

自作。記号の規格は JIS C 0617 (電気用図記号)。試験の図は [電気技術者試験センター](https://www.shiken.or.jp/) が公開している問題用紙。
記号の一覧の元は tommie-fence の [部品ギャラリー](https://github.com/tommie-jp/tommie-fence/blob/main/examples/parts-gallery.ja.md)。

参考: [電気用図記号](https://ja.wikipedia.org/wiki/%E9%9B%BB%E6%B0%97%E7%94%A8%E5%9B%B3%E8%A8%98%E5%8F%B7)
