---
book: nanovna
chapter: 5
id: 5-14
title: U.FL ピグテールの損失
tier: 200
source: 自作
board: —
device: V2
---

# 5-14 U.FL ピグテールの損失

無線のモジュール (Wi-Fi・GPS・LoRa) のアンテナ端子は、小さな **U.FL** (IPEX とも呼ぶ) の
ことが多い。基板の U.FL から筐体の SMA までは、外径 1.13 mm の細い同軸の**ピグテール**
(片端 U.FL・片端 SMA の短いケーブル) でつなぐ。細いケーブルは GHz で損失が大きい (5-13)。
長さ 10 cm のピグテールの損失を、**片端だけ**で測る。

U.FL のプラグを VNA に直に挿す治具は無い。そこで SMA の側を CH0 に挿し、U.FL の側を
**開放のまま**にして S11 を測る。開放の端で全部が跳ね返るので、波はケーブルを**往復**する。
S11 の落ち込みは片道の損失の **2 倍**になる。

## この実験で確かめる式

片道の損失を A (dB) とすると、開放の端で返った S11 は |S11| = −2A (dB)。
1 m あたりの減衰は 5-13 と同じ式 (導体の表皮効果と誘電正接) で見積もる。

1.13 mm のケーブルの寸法は**仮定** (メーカーで違う): 誘電体は FEP (比誘電率 2.1、速度係数 0.69)、
外径 0.66 mm (外部導体の内半径 b = 0.33 mm)。芯線は 50 Ω (オーム) になる太さ (直径 0.20 mm)。
誘電正接は 2 × 10⁻⁴。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/05-transmission-lines/circuit/14-ufl-pigtail.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 CH0 に 10 cm の U.FL ピグテール (U.FL の側は開放)
points:
  open: 7,2
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 4,2 open 50 l=$\mathrm{TL}_1$
  G1: ground 2,3
wires:
  - J1.1 -- 4,2
  - J1.2 -- 2,3
notes:
  - text 5.5,2.7 center: 1.13 mm・10 cm
  - text 7.2,2 left: U.FL プラグ (開放)
```

</details>

- J1 はピグテールの SMA の側 (SMA ジャックのことが多い。CH0 が SMA ジャックなら J-P の変換を 1 つ挟み、
  その先で校正する)
- U.FL の側は何にも挿さない。**開放の端の中心ピンに指や金属を近づけない** (容量が付いて読みが動く)
- check は TL1 の先が「どこにもつながっていない」と言う。**先を開放にするのが意図**

## 掃引の設定

計器は VNA。この題の図は NanoVNA V2 (歴史的な機種) で書いてあり、標準の LiteVNA64 でも同じ手順で測れる (2.4 GHz は H4 の範囲の外)。AD3 とオシロは使わない (S パラメータを見る題)。

この題は実体配線図を付けない — 市販のピグテールを CH0 に挿すだけで、組む回路が無い。

| 項目 | 値 |
| --- | --- |
| 範囲 | 50 MHz〜3 GHz |
| 点数 | 301 |
| 校正 | SOL (1 ポート)。ピグテールを挿す SMA の所で Open / Short / Load |
| 表示 | S11 の Log Mag (0.1 dB/目盛)。平均化を 4〜8 回 (目安) |

`line` の理想のモデルは損失を持たないので、見えるはずの画面 (理想) は **0 dB の上端に乗ったまま**。
丸は上の式で計算した往復の損失 (片道の 2 倍) で、実測はこのあたり (実物は 1.5〜2 倍下) に沈む。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/05-transmission-lines/vna/14-ufl-pigtail.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: v2
sweep: 50M-3G 301
title: 図2 先を開放した 10 cm の S11 (理想は 0 dB。丸は往復の損失の計算値)
dut:
  - line 50 10cm vf 0.69
  - open
traces:
  - S11 logmag 0.1dB
markers:
  - 900M
  - 1.5G
  - 2.4G
notes:
  - mark 900M -0.29dB
  - mark 1.5G -0.37dB
  - mark 2.4G -0.47dB
```

</details>

## 見るべき値

計算値 (仮定の寸法による。実測ではない)。マーカーの読み値は理想のモデルなので 3 点とも 0.00 dB。

| 周波数 | 1.13 mm の 1 m あたり | 10 cm の片道 A | S11 (往復 −2A) | 損失を入れた線路の S11 (LTspice) |
| --- | --- | --- | --- | --- |
| 900 MHz | 1.43 dB | 0.14 dB | **−0.29 dB** | −0.32 dB |
| 1.5 GHz | 1.86 dB | 0.19 dB | **−0.37 dB** | −0.36 dB |
| 2.4 GHz | 2.36 dB | 0.24 dB | **−0.47 dB** | −0.44 dB |

- 1 m あたりで比べると、2.4 GHz で RG-58 (0.62 dB、5-13) の **約 4 倍**。外径が 1/4 ほどなので、
  α<sub>c</sub> (アルファ、導体の損失) がおよそ 1/b に比例する式のとおり。10 cm なら 0.24 dB で済むが、実物は撚り線と
  編組でこの 1.5〜2 倍 (目安) になり、U.FL と SMA の接続ぶんも足される。**2.4 GHz でピグテール
  1 本 0.5 dB 前後**を読めば、だいたい合っている
- 30 cm のピグテールにすると 3 倍になる。**ピグテールは届く一番短いもの**を使う
- 右の列は、損失を入れた線路そのものを LTspice で解いた値。−2A と ±0.04 dB ずれる。
  損失のある線路の Z₀ はわずかに複素数になり、入口の小さな反射と開放の端の反射が
  周波数で強め合い・弱め合うから。**1 点で読まず、前後の点の波打ちの真ん中を読む**

測り方の注意:

- 開放の端は少しだけ電波を出し、端の容量で位相も動く。3 GHz までの 0.4 mm ほどのピンなら、
  放射の損失は読みに効かない (目安)。読みが大きく出たら、手と机から離して測り直す (9-5)
- U.FL は抜き差しの回数に限りがある (メーカーの資料で数十回)。**測るたびに抜き差しを
  しない**。ピグテールを曲げるときも U.FL の根元を持つ
- 片道の損失が分かれば、モジュールのアンテナの利得や送信の電力の計算に**そのまま差し引ける**

## LTspice での確かめ

`sim/14-ufl-pigtail.cir` で 2 つを確かめた。理想のモデルどうしの比べで、実測ではない。

1. 図2 の `dut:` (損失の無い T 素子、先は開放) の S11
2. 損失を入れた線路 (LTspice の LTRA、10 cm)。1 m あたりの R を α<sub>c</sub> + α<sub>d</sub> (Np/m) から
   R = 2 Z₀ (α<sub>c</sub> + α<sub>d</sub>) で決めた (LTRA は G を持てないので、誘電体の損失も R に寄せた)。
   R は周波数で変わるので、周波数ごとに 1 本ずつ置いた

<details><summary>結果の表</summary>

| 図・モデル | 周波数 | 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図2 (損失なし) | 2.4 GHz | S11 | 0.00 dB | 0.00 dB | 合う |
| LTRA (10 cm) | 900 MHz | S11 | −0.29 dB (−2A) | −0.32 dB | 波打ちのぶんずれる (本文で説明) |
| LTRA (10 cm) | 1.5 GHz | S11 | −0.37 dB | −0.36 dB | 合う |
| LTRA (10 cm) | 2.4 GHz | S11 | −0.47 dB | −0.44 dB | 波打ちのぶんずれる (本文で説明) |

</details>

.meas は \|S11\| を線形で出すので (0.963・0.960・0.950)、20 log₁₀ で dB に直した。同じ線路を Python で
ABCD 行列を使って解いても −0.32 / −0.36 / −0.44 dB で、LTspice と合う。−2A の式は入口の反射を
無視した近似で、ずれは ±0.04 dB に収まる。

## 出典

自作。減衰の見積りは表皮効果と誘電正接の式による計算。U.FL は Hirose Electric の小形同軸コネクタの名前。

参考: [Wikipedia "Hirose U.FL"](https://en.wikipedia.org/wiki/Hirose_U.FL)、[Wikipedia "Return loss"](https://en.wikipedia.org/wiki/Return_loss)
