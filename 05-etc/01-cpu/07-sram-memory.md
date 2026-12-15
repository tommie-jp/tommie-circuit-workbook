---
book: etc
chapter: 1
id: 1-7
title: メモリを SRAM で作る — 74HC245 でバスを分けて手で書き込む
tier: 300
scale: large
source: 自作
board: BB
---

# 1-7 メモリを SRAM で作る — 74HC245 でバスを分けて手で書き込む

[1-1](01-cpu-like.md) の CPU もどきのメモリ (ダイオードの ROM) を、**SRAM** に替える。
[1-6](06-dip-switch-memory.md) の DIP スイッチのメモリは番地 5 しか書き換えられなかったが、SRAM なら 16 番地すべてに語を書ける。
カウンタ・LED・クロック (基板 1、1-1 の図1・図3・図4) は 1-1 のままでよく、メモリから基板 1 へ戻る線と番地の線の名前も変わらない。
3 つのメモリの比べは 1-6 の表にある。

**この題は「発展 (大規模)」。** 基板の間の信号が 22 本 (番地 4・データ 8・スイッチ 8・制御 2) で、教科書の回路の規模の上限 (12 本) を超える。
ブレッドボードは 1-1 の基板と合わせて 3 枚で、上限ちょうど。先に 1-1 を組んで動かし、1-6 で DIP スイッチのメモリに替えてから、この題で SRAM と 74HC245 の基板を足す。
動かないときは、計器の設定の下の「書き込みの手順」で、PROG で番地を LED で 1 つずつ確かめながら書き込み、RUN に戻して LED の進み方 (0 1 2 3 4 5 3 …) で読み出しを確かめる。どちらで外れるかで、書き込み側 (74HC245・スイッチ) と読み出し側 (SRAM・基板 1 へ返す線) のどちらかに絞れる。

74HC154 とダイオードを、**SRAM (AS6C62256-55PCN、32K × 8 ビット)** に替える。カウンタの番地 A0〜A3 を SRAM の番地に入れ、
出てきた 8 ビットの語のうち 6 ビット (DQ0〜DQ5 = ENT・CLR・LDn・P0・P1・P2) を、ROM と同じように基板 1 へ返す。
語は**手で書き込む**。番地の上位 (A4〜A14) は GND につなぎ、16 語だけを使う。

**動作は 2 つ。** S3 (スライドスイッチ) で切り替える。

| 動作 | S3 | SRAM | 74HC245 (U4) | できること |
| --- | --- | --- | --- | --- |
| RUN (走らせる) | RUN | 出力が有効 (OEn = L) | 止まっている (Yn = H) | 番地に対応する語が DQ に出て、カウンタを動かす |
| PROG (書き込む) | PROG | 出力が止まる (OEn = H) | 動く (Yn = L) | スイッチの 8 ビットが DQ に出る。WRITE (S2) を押すと、その番地に書き込まれる |

## 回路図

回路図は 4 枚に分ける。同じ名前の端子 (A0〜A3・ENT・LDn・P0〜P2・DQ1・DQ6・DQ7・SD0〜SD7・OEn・WEn・Yn・CLR) は、図をまたいで同じ線だ。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/01-cpu/circuit/07-sram-memory-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 SRAM (AS6C62256) とデータ線
parts:
  U3: ic 14,10 62256
  A0: port 6,6.5
  A1: port 7,7
  A2: port 8,7.5
  A3: port 9,8
  GA: ground 10,15
  VCC: vcc 20,3 5V
  R11: resistor 20,5 20,7 10k
  ENT: port 22,8.5
  VCC: vcc 23,3 5V
  R12: resistor 23,5 23,7 10k
  DQ1: port 25,9
  VCC: vcc 26,3 5V
  R13: resistor 26,5 26,7 10k
  LDn: port 28,9.5
  VCC: vcc 29,3 5V
  R14: resistor 29,5 29,7 10k
  P0: port 31,10
  VCC: vcc 32,3 5V
  R15: resistor 32,5 32,7 10k
  P1: port 34,10.5
  VCC: vcc 35,3 5V
  R16: resistor 35,5 35,7 10k
  P2: port 37,11
  VCC: vcc 38,3 5V
  R17: resistor 38,5 38,7 10k
  DQ6: port 40,11.5
  VCC: vcc 41,3 5V
  R18: resistor 41,5 41,7 10k
  DQ7: port 43,12
  VCC: vcc 14.5,4.5 5V
  GV: ground 14,18
  OEn: port 17,19
  WEn: port 18,18
wires:
  - U3.A0 -| 6,6.5
  - U3.A1 -| 7,7
  - U3.A2 -| 8,7.5
  - U3.A3 -| 9,8
  - U3.A4 -| 10,15
  - U3.A5 -| 10,15
  - U3.A6 -| 10,15
  - U3.A7 -| 10,15
  - U3.A8 -| 10,15
  - U3.A9 -| 10,15
  - U3.A10 -| 10,15
  - U3.A11 -| 10,15
  - U3.A12 -| 10,15
  - U3.A13 -| 10,15
  - U3.A14 -| 10,15
  - U3.DQ0 -| 20,8.5
  - 20,3 -- 20,5
  - 20,7 -- 20,8.5
  - 20,8.5 -- 22,8.5
  - U3.DQ1 -| 23,9
  - 23,3 -- 23,5
  - 23,7 -- 23,9
  - 23,9 -- 25,9
  - U3.DQ2 -| 26,9.5
  - 26,3 -- 26,5
  - 26,7 -- 26,9.5
  - 26,9.5 -- 28,9.5
  - U3.DQ3 -| 29,10
  - 29,3 -- 29,5
  - 29,7 -- 29,10
  - 29,10 -- 31,10
  - U3.DQ4 -| 32,10.5
  - 32,3 -- 32,5
  - 32,7 -- 32,10.5
  - 32,10.5 -- 34,10.5
  - U3.DQ5 -| 35,11
  - 35,3 -- 35,5
  - 35,7 -- 35,11
  - 35,11 -- 37,11
  - U3.DQ6 -| 38,11.5
  - 38,3 -- 38,5
  - 38,7 -- 38,11.5
  - 38,11.5 -- 40,11.5
  - U3.DQ7 -| 41,12
  - 41,3 -- 41,5
  - 41,7 -- 41,12
  - 41,12 -- 43,12
  - U3.VCC |- 14.5,4.5
  - U3.VSS |- 14,18
  - U3.CE |- 14,18
  - U3.OE |- 17,19
  - U3.WE |- 18,18
style:
  grid: off
  pitch: 1.2
```

</details>

- **図1 は SRAM 本体**。U3 (AS6C62256) は 28 ピン。左が番地 (PIN 10〜7 が A0〜A3)、右がデータ (DQ0〜DQ7)、
  下が VSS (PIN 14)・CE (PIN 20)・OE (PIN 22)・WE (PIN 27)、上が VCC (PIN 28)。番地の A4〜A14 は GND に、CE も GND に固定した
  (常に選ばれた状態)。入力のピンは開けない
- DQ の 8 本は、それぞれ 10 kΩ (キロオーム) で H に引いた。SRAM の出力の H は 1 mA を流して 2.4 V 以上までしか保証されず、74HC163 の入力の H の
  しきい値 (3.15 V 以上) に届かないことがある。プルアップが出力を 5 V まで持ち上げる。SRAM の出力の L は 2 mA で 0.4 V 以下で、
  プルアップの 0.5 mA には十分だ
- OEn は SRAM の OE (PIN 22)、WEn は WE (PIN 27) につなぐ端子。動作で決まる (図4)

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/01-cpu/circuit/07-sram-memory-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 データの書き込み側 (74HC245)
parts:
  U4: dip20 16,10 74HC245
  SD0: port 7,8.6
  SD1: port 8,9
  SD2: port 9,9.4
  SD3: port 10,9.8
  SD4: port 11,10.2
  SD5: port 12,10.6
  SD6: port 13,11
  SD7: port 14,11.4
  VCC: vcc 13,5 5V
  VCC: vcc 17.5,5 5V
  GN: ground 15,15
  ENT: port 18,9
  DQ1: port 19,9.4
  LDn: port 20,9.8
  P0: port 21,10.2
  P1: port 22,10.6
  P2: port 23,11
  DQ6: port 24,11.4
  DQ7: port 25,11.8
  Yn: port 27,8.6
wires:
  - U4.A1 -| 7,8.6
  - U4.A2 -| 8,9
  - U4.A3 -| 9,9.4
  - U4.A4 -| 10,9.8
  - U4.A5 -| 11,10.2
  - U4.A6 -| 12,10.6
  - U4.A7 -| 13,11
  - U4.A8 -| 14,11.4
  - U4.DIR -| 13,5
  - U4.VCC -| 17.5,5
  - U4.GND -| 15,15
  - U4.B1 -| 18,9
  - U4.B2 -| 19,9.4
  - U4.B3 -| 20,9.8
  - U4.B4 -| 21,10.2
  - U4.B5 -| 22,10.6
  - U4.B6 -| 23,11
  - U4.B7 -| 24,11.4
  - U4.B8 -| 25,11.8
  - U4.OE -| 27,8.6
style:
  grid: off
  pitch: 1.2
```

</details>

- **図2 は書き込みのバス**。U4 (74HC245、8 ビットのバストランシーバ) の A1〜A8 (PIN 2〜9) が、スイッチの SD0〜SD7 (図3)、
  B1〜B8 (PIN 18〜11) が DQ0〜DQ7 につながる。DIR (PIN 1) は +5 V で、A から B へ向かう向きに固定した。
  OE (PIN 19) は Yn。**Yn が L のときだけ**、スイッチの値が DQ に出る。H のときは出力が浮き (ハイインピーダンス)、SRAM の出力と
  ぶつからない

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/01-cpu/circuit/07-sram-memory-3.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図3 データのスイッチ (DIP スイッチ 2 個)
parts:
  VCC: vcc 4,4 5V
  R19: resistor 4,5 4,7 10k
  SW1a: switch 4,8 4,10
  SD0: port 6,7
  VCC: vcc 7,4 5V
  R20: resistor 7,5 7,7 10k
  SW1b: switch 7,8 7,10
  SD1: port 9,7
  VCC: vcc 10,4 5V
  R21: resistor 10,5 10,7 10k
  SW1c: switch 10,8 10,10
  SD2: port 12,7
  VCC: vcc 13,4 5V
  R22: resistor 13,5 13,7 10k
  SW1d: switch 13,8 13,10
  SD3: port 15,7
  VCC: vcc 16,4 5V
  R23: resistor 16,5 16,7 10k
  SW2a: switch 16,8 16,10
  SD4: port 18,7
  VCC: vcc 19,4 5V
  R24: resistor 19,5 19,7 10k
  SW2b: switch 19,8 19,10
  SD5: port 21,7
  VCC: vcc 22,4 5V
  R25: resistor 22,5 22,7 10k
  SW2c: switch 22,8 22,10
  SD6: port 24,7
  VCC: vcc 25,4 5V
  R26: resistor 25,5 25,7 10k
  SW2d: switch 25,8 25,10
  SD7: port 27,7
  GS: ground 25,11
wires:
  - 4,4 -- 4,5
  - 4,7 -- 4,8
  - 4,10 -- 4,11
  - 4,7 -- 6,7
  - 7,4 -- 7,5
  - 7,7 -- 7,8
  - 7,10 -- 7,11
  - 7,7 -- 9,7
  - 10,4 -- 10,5
  - 10,7 -- 10,8
  - 10,10 -- 10,11
  - 10,7 -- 12,7
  - 13,4 -- 13,5
  - 13,7 -- 13,8
  - 13,10 -- 13,11
  - 13,7 -- 15,7
  - 16,4 -- 16,5
  - 16,7 -- 16,8
  - 16,10 -- 16,11
  - 16,7 -- 18,7
  - 19,4 -- 19,5
  - 19,7 -- 19,8
  - 19,10 -- 19,11
  - 19,7 -- 21,7
  - 22,4 -- 22,5
  - 22,7 -- 22,8
  - 22,10 -- 22,11
  - 22,7 -- 24,7
  - 25,4 -- 25,5
  - 25,7 -- 25,8
  - 25,10 -- 25,11
  - 25,7 -- 27,7
  - 4,11 -- 25,11
notes:
  - text 4,14 small: "SW1 と SW2 は 4 連 DIP スイッチ。ON (閉) にした位置が 0、OFF (開) が 1"
  - text 4,15 small: "SD0 から SD7 の 8 ビット。カウンタへ戻るのは 6 ビット"
style:
  grid: off
  pitch: 1.2
```

</details>

- **図3 は語を作るスイッチ**。SW1 (4 連) の 1〜4 番が SD0〜SD3、SW2 (4 連) の 1〜4 番が SD4〜SD7。
  SD0 = ENT、SD1 = CLR、SD2 = LDn、SD3 = P0、SD4 = P1、SD5 = P2 で、SD6・SD7 は使わない (DQ6・DQ7、書いても読んでも何も起きない)。
  **ON (閉) が 0、OFF (開) が 1**。全部 OFF が `FF` で、[1-6](06-dip-switch-memory.md) の DIP スイッチのメモリと同じ並びだ (SW1 の 3 番と SW2 の 2 番を ON にすると `B3`)。
  SD0〜SD7 は 10 kΩ で H に引いてあり、U4 の入力を浮かせない

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/01-cpu/circuit/07-sram-memory-4.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図4 動作の切り替え (RUN / PROG)・書き込みボタン・CLR
parts:
  VCC: vcc 6,4 5V
  R29: resistor 6,5 6,7 10k
  WEn: port 4,7
  VCC: vcc 10,4 5V
  R28: resistor 10,5 10,7 10k
  Yn: port 12,7
  VCC: vcc 14,4 5V
  R27: resistor 14,5 14,7 10k
  OEn: port 16,7
  S2: button 6,9 10,9
  S3: spdt 17,14 mirror
  GS: ground 19,17
  VCC: vcc 22,4 5V
  R30: resistor 22,5 22,7 10k
  CLR: port 24,8
  S1: button 22,9 22,11
  GC: ground 22,12
  D7: diode 22,7 20,7
  DQ1: port 18,7
wires:
  - 6,4 -- 6,5
  - 6,7 -- 6,9
  - 6,7 -- 4,7
  - 10,4 -- 10,5
  - 10,7 -- 10,9 -- 10,12
  - 10,7 -- 12,7
  - 14,4 -- 14,5
  - 14,7 -- 14,12
  - 14,7 -- 16,7
  - S3.1 -| 14,12
  - S3.2 -| 10,12
  - S3.in -| 19,17
  - 22,4 -- 22,5
  - 22,7 -- 22,8
  - 22,8 -- 22,9
  - 22,11 -- 22,12
  - 22,8 -- 24,8
  - 20,7 -- 18,7
notes:
  - text 4,1 small: "S3 は RUN の位置で描いた (OEn が L、Yn は R28 で H)"
style:
  grid: on
  pitch: 1.2
```

</details>

- **図4 は動作の切り替えと CLR**。S3 は SPDT のスライドスイッチで、共通のピンが GND。RUN の側は OEn (SRAM の OE) を L にし、
  PROG の側は Yn (U4 の OE) を L にする。**どちらの側にも倒していない間 (切り替えの途中) は、OEn も Yn も R27・R28 で H になり、
  SRAM も U4 も出力が止まる**。図は RUN の位置で描いた
- **WRITE (S2)** は、WEn と Yn の間のボタン。Yn が L の PROG のときだけ、押すと WEn が L になる。RUN のときは Yn が H なので、
  押しても何も起きない (RUN で押し間違えても書き込まない)
- **CLR は S1 とダイオードで作る**。SRAM の出力は H も L も強く出すので、ROM のように S1 で列を L に引くことができない。
  そこで CLR の線に 10 kΩ (R30) を付けて H に引き、S1 が GND へ落とし、DQ1 が L のときはダイオード D7 (1N4148、カソードが DQ1 側)
  が CLR を L にする。DQ1 が H のときは D7 が逆向きで、CLR を H のままにする。CLR (PIN 1) の L は約 0.65 V (DQ1 の L + ダイオード)

## 実体配線図

**ブレッドボード**: 基板 1 (half) は 1-1 の図4 のまま。メモリは **基板 2 (full)** と **基板 3 (half)** の 2 枚に分ける。
基板 2 に SRAM (U3)・データのスイッチ (SW1・SW2 と集合抵抗 RN1)・動作の切り替え (S3)・WRITE (S2)・CLR (S1) を、
基板 3 に 74HC245 (U4)・DQ のプルアップ (RN2)・D7 を組む。基板 1 と基板 2 は 12 本、基板 2 と基板 3 は 20 本のジャンパ線でつなぐ (下の表)。

AS6C62256-55PCN は **600 mil (幅 0.6 インチ) の DIP** で、図5 はフェンスの幅広 DIP の置き方 (`dip28/wide`、ピンの行は d 行と h 行) で描いた。
ピンの行が溝をはさんで 6 穴離れ、胴の下の e・f・g 行には何も挿せない。配線に使えるのは、上の a〜c 行と下の i・j 行の 5 行だけだ。
この 5 行に、U3 の DQ 8 本を U4 へ、スイッチの SD 8 本を U4 へつなぐ線 16 本を並べると、線が重なって追えない。
そこで、ブレッドボードの順位 (half → full → full + half) の次の **full + half** に進め、基板 1 と合わせて **half 2 枚と full 1 枚**にした。

基板 2 は、基板 1 から A0〜A3 (下の箱)・ENT・LDn (下の箱)・P0〜P2 (上の箱)・CLR と電源 (右上の箱) を受ける。
基板 3 へは、DQ0〜DQ7・SD0〜SD7・Yn・CLR・電源を渡す。箱のピンの名前が同じもの (基板 2 の「基板 3 へ」の箱と、基板 3 の「基板 2 から」の箱) を 1 本ずつつなぐ。図5 は、この 2 枚を 1 つの図に縦に並べた。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/01-cpu/breadboard/07-sram-memory.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図5 ブレッドボード 2 枚 (SRAM のメモリ)
sheets:
  - name: 基板2
    board: full
    parts:
      P1:
        type: device
        at: top
        label: 基板 1 から (CLR・電源)
        pins: [CLR, GND, +5V]
      P3:
        type: device
        at: top
        label: 基板 3 (電源・CLR)
        pins: [+5V, GND, CLR]
      T13:
        type: device
        at: top
        label: 基板 1 から・基板 3 へ (上)
        pins: [DQ6, DQ7, DQ5, P2, P1, DQ4, P0, DQ3]
      TSD:
        type: device
        at: top
        label: 基板 3 へ (SD)
        pins: [SD0, SD1, SD2, SD3, SD4, SD5, SD6, SD7]
      B13:
        type: device
        at: bottom
        label: 基板 1 から・基板 3 へ (下)
        pins: [Yn, A3, A2, A1, A0, DQ0, ENT, DQ1, LDn, DQ2]
      U3: dip28/wide @ d15 AS6C62256-55PCN
      S3: slide-switch h6 h7 h8
      R27: resistor j6 +b6 10k
      S2: button @ e8
      R29: resistor a8 +t8 10k
      R28: resistor j10 +b10 10k
      SW1: dip8 @ e34 l=DIP1
      SW2: dip8 @ e38 l=DIP2
      RN1: sip9 @ b33 l=10k-8
      S1: button @ e54
      R30: resistor a56 +t56 10k
    wires:
      - P1.+5V -- +t61 red
      - P1.GND -- -t60 black
      - P1.CLR -- c54 white
      - P3.CLR -- b54 white
      - P3.+5V -- +t49 red
      - P3.GND -- -t50 black
      - +t62 -- +b62 red
      - -t59 -- -b59 black
      - j54 -- -b54 black
      - j7 -- -b7 black
      - a15 -- +t15 red
      - a17 -- -t17 black
      - a18 -- -t18 black
      - a19 -- -t19 black
      - a20 -- -t20 black
      - a22 -- -t22 black
      - a23 -- -t23 black
      - b21 -- b6 green
      - c6 -- g6 green
      - c16 -- c10 green
      - T13.DQ7 -- a24 orange [v40, h157, v66]
      - T13.DQ6 -- c25 orange [v46, h177, v100]
      - T13.DQ5 -- b26 orange [v34, h137, v92]
      - T13.P2 -- a26 white [v28, h117, v78]
      - T13.DQ4 -- b27 orange [v16, h77, v110]
      - T13.P1 -- a27 white [v22, h97, v84]
      - T13.DQ3 -- c28 orange [v4, h37, v142]
      - T13.P0 -- a28 white [v10, h57, v96]
      - j15 -- -b15 black
      - j16 -- -b16 black
      - j17 -- -b17 black
      - j18 -- -b18 black
      - j19 -- -b19 black
      - j20 -- -b20 black
      - j28 -- -b28 black
      - B13.Yn -- i8 blue
      - B13.A3 -- j21 purple [v-38, h94, v-64]
      - B13.A2 -- j22 purple [v-31, h74, v-71]
      - B13.A1 -- j23 purple [v-24, h54, v-78]
      - B13.A0 -- j24 purple [v-17, h34, v-85]
      - B13.ENT -- j25 purple [v-10, h-6, v-92]
      - B13.DQ0 -- i25 orange [v-10, h14, v-116]
      - B13.DQ1 -- j26 orange [v-24, h-26, v-78]
      - B13.LDn -- j27 purple [v-31, h-46, v-71]
      - B13.DQ2 -- i27 orange [v-38, h-66, v-88]
      - a33 -- +t33 red
      - TSD.SD0 -- a34 yellow
      - TSD.SD1 -- a35 yellow
      - TSD.SD2 -- a36 yellow
      - TSD.SD3 -- a37 yellow
      - TSD.SD4 -- a38 yellow
      - TSD.SD5 -- a39 yellow
      - TSD.SD6 -- a40 yellow
      - TSD.SD7 -- a41 yellow
      - j34 -- -b34 black
      - j35 -- -b35 black
      - j36 -- -b36 black
      - j37 -- -b37 black
      - j38 -- -b38 black
      - j39 -- -b39 black
      - j40 -- -b40 black
      - j41 -- -b41 black
  - name: 基板3
    board: half
    parts:
      PW:
        type: device
        at: top
        label: 基板 2 から
        pins: [+5V, GND, CLR]
      TA:
        type: device
        at: top
        label: 基板 2 から (Yn・DQ0〜3)
        pins: [Yn, DQ0, DQ1, DQ2, DQ3]
      TB:
        type: device
        at: top
        label: 基板 2 から (DQ4〜7)
        pins: [DQ4, DQ5, DQ6, DQ7]
      BB:
        type: device
        at: bottom
        label: 基板 2 から (SD)
        pins: [SD0, SD1, SD2, SD3, SD4, SD5, SD6, SD7]
      U4: dip20 @ e8 74HC245
      RN2: sip9 @ b10 r180 l=10k-8
      D7: diode a3(K) a7(A)
    wires:
      - PW.+5V -- +t1 red
      - PW.GND -- -t2 black
      - PW.CLR -- b7 white
      - +t30 -- +b30 red
      - -t30 -- -b30 black
      - a8 -- +t8 red
      - j8 -- +b8 red
      - j17 -- -b17 black
      - TA.Yn -- a9 blue [v4, h7, v102]
      - TA.DQ0 -- a10 orange [v4, h7, v102]
      - TA.DQ1 -- a11 orange [v4, h-13, v102]
      - TA.DQ2 -- a12 orange [v4, h-33, v102]
      - TA.DQ3 -- a13 orange [v11, h-53, v95]
      - TB.DQ4 -- a14 orange [v18, h-90, v88]
      - TB.DQ5 -- a15 orange [v25, h-112, v81]
      - TB.DQ6 -- a16 orange [v32, h-134, v74]
      - TB.DQ7 -- a17 orange [v39, h-156, v67]
      - a18 -- +t18 red
      - d11 -- d3 orange
      - BB.SD0 -- j9 yellow
      - BB.SD1 -- j10 yellow
      - BB.SD2 -- j11 yellow
      - BB.SD3 -- j12 yellow
      - BB.SD4 -- j13 yellow
      - BB.SD5 -- j14 yellow
      - BB.SD6 -- j15 yellow
      - BB.SD7 -- j16 yellow
```

</details>

- **U3 (AS6C62256) は 15〜28 列** (`@ d15`)、切り欠きが左。上の行 (d 行) に 28 番 (VCC、15 列) から 15 番 (DQ3、28 列) まで、
  下の行 (h 行) に 1 番 (A14、15 列) から 14 番 (VSS、28 列) まで並ぶ。ピンの番号は胴の縁、名前はそのすぐ内側に出る
- **電源と GND は縦 1 本**: VCC は `a15` から + レールへ (赤)。GND は、上の行の A13・A8・A9・A11・A10・CE (`a17`〜`a20`・`a22`・`a23`) を上の − レールへ、
  下の行の A14・A12・A7・A6・A5・A4 (`j15`〜`j20`) と VSS (`j28`) を下の − レールへ落とす (黒)。A4〜A14 と CE を GND に固定した回路図 (図1) のとおりだ
- **番地**: 基板 1 の A0〜A3 を、下の箱から下の行の 24〜21 列 (`j24`〜`j21`、PIN 10〜7) へ入れる (紫)
- **DQ**: 下の行の DQ0〜DQ2 (25〜27 列) と、上の行の DQ3〜DQ7 (28〜24 列) を、基板 3 の U4 の B 側へ渡す (橙)。
  下の行の穴は各列に `i` と `j` の 2 つだけなので、基板 1 の線 (ENT は 25 列、LDn は 27 列、紫) と DQ の線 (橙) を 1 つずつ入れる。
  上の行の DQ3〜DQ5 (28・27・26 列) には、基板 1 の P0・P1・P2 (白) を `a` 行に、DQ の線 (橙) を `c28`・`b27`・`b26` に入れる。
  DQ6・DQ7 (25・24 列) の線は `c25`・`a24` に入れる (箱の線が交わらない穴を選んだ)。
  10 kΩ のプルアップ (図1 の R11〜R18) は、基板 3 の U4 の B 側に付けた
- **OE と WE**: OE (PIN 22、21 列) の `b21` から緑の線を 6 列へ引き (`b6`)、`c6` から溝をまたぐ縦の線で 6 列の下 (`g6`) へ渡す。
  WE (PIN 27、16 列) の `c16` から緑の線を S2 の上のピンの列 (10 列) へ引く
- **S3 (スライドスイッチ)** は 6〜8 列 (`h6`〜`h8`) で、1 番が RUN 側 (OEn)、2 番が共通 (GND、`j7` から下の − レールへ)、3 番が PROG 側 (Yn)。
  R27 (OEn を H に引く) は `j6` と + レールの間、R28 (Yn を H に引く) は `j10` と + レールの間に立てる
- **S2 (WRITE)** は 8〜10 列 (`e8`)。上のピンの列 (8・10 列の上) が WEn で、R29 は `a8` と上の + レールの間。
  下のピンの列 (8・10 列の下) が Yn で、S3 の 3 番 (8 列) と同じ組だ。基板 3 へ渡す Yn の線は `i8`。
  Yn が L の PROG のときだけ、押すと WEn が L になる (回路図の図4 のとおり)
- **S1 (CLR)** は 54〜56 列 (`e54`)。上のピンの列が CLR、下のピンの列が GND (`j54` から下の − レールへ)。
  R30 は `a56` と上の + レールの間。CLR の線は、基板 1 から `c54`、基板 3 へ `b54` の 2 本を、同じ列の別の穴に入れる
- **データのスイッチ**: SW1 は 34〜37 列、SW2 は 38〜41 列 (切り欠きが左)。n 番のスイッチが n 番目の列の上の組と下の組をつなぐ。
  上の組を SD0〜SD7、下の組を GND にした (下の組は `j34`〜`j41` から − レールへ、黒の 8 本)。
  集合抵抗 RN1 (10 kΩ × 8、図3 の R19〜R26) は `b33` から 9 本のピンを挿し、共通のピン (1 番、33 列) を `a33` から + レールへ、
  残りの 8 本を SD の列 (34〜41 列の上) に入れる。SD の線は `a34`〜`a41` から基板 3 へ渡す
- **電源**: 基板 1 の +5 V と GND は、右上の箱から `+t61` と `-t60` へ入れる。基板 3 への電源は `+t49` と `-t50` から出す。
  上下のレールは、+ が `+t62` と `+b62`、− が `-t59` と `-b59` の線でつなぐ。**赤は +5 V の線だけ、黒は GND の線だけ**に使った

- **U4 (74HC245) は 8〜17 列** (`@ e8`)、切り欠きが左。上の行に 20 番 (VCC、8 列)、19 番 (OE = Yn、9 列)、18〜11 番 (B1〜B8、10〜17 列)、
  下の行に 1 番 (DIR、8 列)、2〜9 番 (A1〜A8、9〜16 列)、10 番 (GND、17 列) が並ぶ。VCC は `a8` から + レールへ、
  DIR は `j8` から下の + レールへ (A から B の向きに固定)、GND は `j17` から下の − レールへ、縦 1 本ずつ落とす
- **基板 2 から入る線**: 上の 2 つの箱の Yn を `a9` (OE の列) へ、DQ0〜DQ7 を `a10`〜`a17` (B1〜B8 の列) へ、下の箱の SD0〜SD7 を `j9`〜`j16` (A1〜A8 の列) へ入れる
- **DQ のプルアップ RN2** (10 kΩ × 8、図1 の R11〜R18) は、B の列の上 (`b10`、向きを反転) に挿す。共通のピン (1 番) が右端の 18 列で、
  `a18` から + レールへ (赤)。残りの 8 本のピンが 17〜10 列 (B8〜B1) に入る
- **D7 (1N4148)** は、カソード (線の入った側) を 3 列 (`a3`)、アノードを 7 列 (`a7`) に挿す。
  カソードの列 (3 列) を、橙の線 (`d3` と `d11`) で B2 = DQ1 の列 (11 列) につなぐ。アノードの列 (7 列) に、基板 2 の CLR の線 (白) を `b7` へ入れる

### ブレッドボードどうしの線と、回路図との対応

基板 1 から基板 2 へ (12 本。1-1 の図4 の箱のピンの名前のとおり):

| 基板 1 のピン | 基板 2 の箱 | 基板 2 の穴 |
| --- | --- | --- |
| A0・A1・A2・A3 | 基板 1 から・基板 3 へ (下) | `j24`・`j23`・`j22`・`j21` (U3 の PIN 10・9・8・7) |
| ENT・LDn | 基板 1 から・基板 3 へ (下) | `j25`・`j27` (U3 の DQ0・DQ2 の列) |
| P0・P1・P2 | 基板 1 から・基板 3 へ (上) | `a28`・`a27`・`a26` (U3 の DQ3・DQ4・DQ5 の列) |
| CLR | 基板 1 から (CLR・電源) | `c54` (S1 の上のピンの列) |
| +5 V・GND | 基板 1 から (CLR・電源) | `+t61`・`-t60` |

基板 2 から基板 3 へ (20 本。同じ名前のピンどうしを 1 本ずつ):

| 名前 | 基板 2 の穴 | 基板 3 の穴 |
| --- | --- | --- |
| DQ0・DQ1・DQ2 | `i25`・`j26`・`i27` (U3 の PIN 11・12・13 の列) | `a10`・`a11`・`a12` (U4 の B1・B2・B3) |
| DQ3〜DQ7 | `c28`・`b27`・`b26`・`c25`・`a24` (U3 の PIN 15〜19 の列) | `a13`〜`a17` (U4 の B4〜B8) |
| SD0〜SD7 | `a34`〜`a41` (SW の上の組、RN1) | `j9`〜`j16` (U4 の A1〜A8) |
| Yn | `i8` (S2 の下のピンと S3 の 3 番の列) | `a9` (U4 の OE) |
| CLR | `b54` (S1 の上のピンの列) | `b7` (D7 のアノードの列) |
| +5 V・GND | `+t49`・`-t50` | `+t1`・`-t2` |

回路図の線と、ブレッドボードの穴の対応:

| 線の名前 | 回路図 | 基板 2 | 基板 3 |
| --- | --- | --- | --- |
| A0〜A3 | 図1 U3 PIN 10〜7 | 24〜21 列の下 (PIN 10〜7) | — |
| DQ0 (ENT) | 図1 U3 PIN 11、R11、図2 U4 B1 | 25 列の下 (PIN 11) | 10 列の上 (B1、RN2) |
| DQ1 | 図1 U3 PIN 12、R12、図2 U4 B2、図4 D7 | 26 列の下 (PIN 12) | 11 列の上 (B2、RN2、D7 のカソードへ) |
| DQ2 (LDn) | 図1 U3 PIN 13、R13、図2 U4 B3 | 27 列の下 (PIN 13) | 12 列の上 (B3、RN2) |
| DQ3〜DQ5 (P0〜P2) | 図1 U3 PIN 15〜17、R14〜R16、図2 U4 B4〜B6 | 28〜26 列の上 (PIN 15〜17) | 13〜15 列の上 (B4〜B6、RN2) |
| DQ6・DQ7 | 図1 U3 PIN 18・19、R17・R18、図2 U4 B7・B8 | 25・24 列の上 (PIN 18・19) | 16・17 列の上 (B7・B8、RN2) |
| OEn | 図1 U3 PIN 22、図4 R27・S3 | 21 列の上 (PIN 22)、6 列 (S3 の 1 番、R27) | — |
| WEn | 図1 U3 PIN 27、図4 R29・S2 | 16 列の上 (PIN 27)、8・10 列の上 (S2、R29) | — |
| Yn | 図2 U4 OE、図4 R28・S2・S3 | 8・10 列の下 (S2、R28)、8 列 (S3 の 3 番) | 9 列の上 (U4 の OE) |
| SD0〜SD7 | 図2 U4 A1〜A8、図3 R19〜R26・スイッチ | 34〜41 列の上 (RN1、スイッチ) | 9〜16 列の下 (A1〜A8) |
| CLR | 図4 R30・S1・D7 のアノード、U1 の CLR | 54・56 列の上 (S1、R30) | 7 列の上 (D7 のアノード) |

`breadboard-fence check` が出したネットリストは、この表のとおりだった。2 枚の図を合わせて (同じ名前の箱のピンを 1 本の線として) 回路図の図1〜3 と一致した。
たとえば、基板 2 の DQ0 の線は `B13.ENT, B13.DQ0, U3.DQ0`、OEn は `U3.OE, S3.1, R27.1`、Yn は `B13.Yn, S3.3, S2.2a, S2.2b, R28.1`、
基板 3 の DQ1 の線は `TA.DQ1, U4.B2, RN2.8, D7.K` だった。ブレッドボードでは、回路図の 1 つの線が「U3 のピン・基板 1 への線・基板 3 への線」の複数の穴になり、
同じ列の別の穴にまとめてある。S3 は、回路図の 1 番 (RUN) と共通 (GND) を、ブレッドボードでは 1 番・2 番に、PROG 側を 3 番に割り当てた。

## 計器の設定

計器と、走らせるときの設定 (AD3 の Supplies・Wavegen・Logic) は [1-1](01-cpu-like.md) の「計器の設定」と同じで、AD3 は基板 1 (1-1 の図4) につなぐ。
オシロ・ロジックアナライザの画面は 1-1 の図5・図6 と同じなので、この題には載せない (前の題と同じ図は再掲しない)。
書き込むときだけ、W1 を 1 周期ずつ出す設定にする (下の手順)。

**書き込みの手順** (サンプルのプログラム `FF FF FF FF FF B3 FF …` を書く)

まず AD3 の Wavegen の W1 を、**1 回押すごとにクロックが 1 周期だけ出る**設定にする (Square、Amplitude 2.5 V、Offset 2.5 V、
繰り返し 1 回 (Burst 1) で Run を押すたびに 1 周期。設定の名前は WaveForms で確認していない)。クロックを 1 つ出すと、PC の番地が 1 つ進む。

1. Supplies を 5 V にして入れる。**S3 を PROG に倒す**。スイッチ (SW1・SW2) は全部 OFF (= `FF`)。WRITE は押さない
2. **S1 を押しながら W1 を 1 回出す**。CLR が効き、番地が 0 になる (LED が全部消える)
3. WRITE (S2) を押して離す。**番地 0 に `FF` が書かれた**
4. W1 を 1 回出す。番地が 1 つ進む (LED で確かめる)。WRITE を押して離す。3 と 4 を繰り返して、**番地 0〜15 のすべてに `FF` を書く**
   (16 回書き、15 回進める。番地 15 の次は 0 に戻る)
5. S1 を押しながら W1 を 1 回出して番地を 0 に戻し、W1 を 5 回出して番地 5 (LED が 0101) にする
6. **SW1 の 3 番 (LDn) と SW2 の 2 番 (P2) を ON にする** (= `B3`)。WRITE を押して離す。番地 5 に `B3` が書かれた
7. 走らせる: **S3 を RUN に倒す**。S1 を押しながら W1 を 1 回出して番地を 0 に戻す。W1 を **1 Hz の連続** (1-1 の計器の設定) に戻して S1 を離す。
   LED が 0 1 2 3 4 5 3 4 5 3 … と進む (1-1 の図5 と同じ)

書き込みのときに守ること:

- **W1 を出すとき (番地を進めるとき) は、SW1 の 1・2・3 番 (ENT・CLR・LDn) が OFF** であること。PROG の間、スイッチの値が DQ に出て、
  そのまま基板 1 のカウンタの ENT・CLR・LDn・P0〜P2 に入るので、`B3` のように LDn が 0 の語をスイッチに作ったまま W1 を出すと、
  カウンタが番地を進めずに飛ぶ。番地 5 に `B3` を書くのを最後にしたのは、このためだ
- WRITE を押している間は、スイッチを動かさない。押して離してから動かす
- S3 を倒すときは WRITE を押さない
- 語を読み直すには、S3 を RUN にして、S1 を押しながら W1 を 1 回出し、W1 を 1 Hz にして LED を見る。番地を 1 つずつ見るなら、
  PROG に戻す前に W1 を止める

## 見るべき値

走らせたときの番地の動きは 1-1 の「見るべき値」の表と同じ (0 1 2 3 4 5 3 4 5 3 …)。

### バスがぶつからない理由と、74HC245 を選んだ理由

- DQ の線を駆動できるのは SRAM (OE が L のとき) と U4 (Yn が L のとき) の 2 つだけで、**S3 が同時に両方を有効にしない**
  (RUN は SRAM だけ、PROG は U4 だけ、途中は両方止まる)。SRAM の OE が H になると、出力は tOHZ = 20 ns 以内に止まる。
  U4 の出力が出るのは OE が L になってから 46 ns 以内 (SN74HC245 の ten の最大、25 °C)。スイッチを倒すのは人の手で数十 ms かかるので重ならない。
  S3 は**切り替えの途中で両方の側が触れない型** (ブレーク・ビフォア・メイク) を選ぶ。品による (確認していない)
- **WRITE で WE が L になると、SRAM の出力は OE に関係なく止まる** (データシートの動作表: 書き込みは CE = L・WE = L で、出力は入力側になる)。
  OE が H のときは、tWP > tWHZ + tDW の条件 (OE が L のときの注意書き) は関係しない
- **直列の抵抗 (1 kΩ など) でスイッチを DQ につなぐ案は取らなかった**。RUN のとき、閉じたスイッチが SRAM の出力を GND へ引く。
  SRAM の出力の H は 1 mA を流して 2.4 V 以上しか保証されず、1 kΩ で GND へ引くと 2.4 mA 流れて H が 74HC163 の入力のしきい値
  (3.15 V 以上) より下がりうる。RUN でスイッチが効かないようにするには、ゲート (U4) が要る

**データシートの時間と、この回路の余裕** (AS6C62256-55、5 V)

| 項目 | データシート | この回路 |
| --- | --- | --- |
| tAA 番地 → データ | 55 ns 以下 | RUN で番地が変わってから 55 ns でデータが決まる |
| tOHZ OE → 出力停止 | 20 ns 以下 | S3 を PROG に倒したあと 20 ns で SRAM の出力が止まる (人の手より十分速い) |
| tAW 番地 → 書き込みの終わり | 50 ns 以上 | 番地は W1 で決めてから WRITE を押す (数 ms 以上) |
| tWP 書き込みパルスの幅 | 45 ns 以上 | ボタンを押している時間 (数 ms 以上)。接点のはね返り (バウンス) で幅の短いパルスが出ても、データと番地は同じなので、最後の長いパルスで同じ語が書かれる |
| tDW 書き込みの終わりまでにデータを決めておく時間 | 25 ns 以上 | スイッチを動かさない (押す前に決めておく) |
| tDH / tWR / tAS | 0 ns 以上 | WRITE を離してからスイッチを動かす |

RUN の上限は、U1 の CLK → Q が 41 ns (74HC163 の最大、25 °C) + SRAM の tAA が 55 ns + CLR の線が H に戻る時間 (R30 の 10 kΩ × 約 45 pF ≒ 0.45 µs (マイクロ秒) で、
0.7 V から 3.15 V まで約 0.38 µs) + U1 の CLR の準備時間 32 ns ≒ 0.51 µs、つまり**約 2 MHz が上限の見積もり** (実測していない。
容量は入力容量・ダイオード・ブレッドボードの浮遊容量を合わせた仮定)。ENT と LDn は SRAM の出力から直接 U1 に入るので、これより速い。
R30 を 4.7 kΩ にすれば上限は上がるが、この題は 1 Hz で使うので 10 kΩ のままにした。

**電流**: SRAM の ICC が最大 45 mA (最短のサイクルのとき、データシート)。LED 4 つが 3.8 mA × 4 ≒ 15 mA。
10 kΩ のプルアップ 20 本 (DQ 8 本、SD0〜SD7 の 8 本、OEn・Yn・WEn・CLR の 4 本) が全部 L でも 0.5 mA × 20 = 10 mA。
74HC163 と 74HC245 の静止電流は数 µA〜数十 µA。**合計は最大でも約 70 mA** で、ブレッドボード全体の 500 mA、1 穴の 200 mA の限度より十分小さい
(最大の 1 本は SRAM の +5 V の 45 mA)。

**電源を切ると SRAM の中身は消える**。SRAM は電源が 1.5 V (データシートの保持電圧の最小) 以上ないと語を覚えていられず、
この回路にはバッテリーが無い。**電源を入れるたびに、16 語 (最低でも番地 0〜5) を書き直す**。
ダイオードの ROM・DIP スイッチのメモリ・本物の ROM がある理由はここにある。6116 (2K × 8、24 ピン、幅 0.6 インチ) も同じ作りでよい
(番地 A4〜A10 を GND、データは IO0〜IO7)。この題では作らない (入手性は確認していない)。

## 部品

基板 1 の部品は [1-1](01-cpu-like.md) の部品の表のまま (U1・D1〜D4・R1〜R4)。

| 記号 | 部品 | 値・型番 | 数 |
| --- | --- | --- | --- |
| U3 | SRAM 32K × 8 (DIP-28、**幅 0.6 インチ**) | AS6C62256-55PCN (Alliance Memory) | 1 |
| U4 | 8 ビット バス トランシーバ (DIP-20) | 74HC245 (SN74HC245N など) | 1 |
| SW1、SW2 | 4 連 DIP スイッチ (DIP-8、幅 0.3 インチ) | 1-6 と同じ (ピッチ 2.54 mm。n 番が PIN n と PIN 9−n をつなぐ品) | 2 |
| RN1、RN2 | 集合抵抗 (SIL 9 ピン、共通付き) | 10 kΩ × 8 (RN1 = 図3 の R19〜R26、RN2 = 図1 の R11〜R18) | 2 |
| R27〜R30 | 抵抗 (1/4 W) | 10 kΩ | 4 |
| D7 | 小信号ダイオード | 1N4148 | 1 |
| S1 | タクトスイッチ (CLR) | 6 mm | 1 |
| S2 | タクトスイッチ (WRITE) | 6 mm | 1 |
| S3 | スライドスイッチ (SPDT) | 切り替えの途中で両側が触れない型 (ブレーク・ビフォア・メイク) | 1 |
| — | ブレッドボード | half 2 枚 (基板 1・基板 3)、full 1 枚 (基板 2) | 3 |

- AS6C62256-55PCN は 28 ピンの 600 mil PDIP で、図5 はフェンスの幅広 DIP の置き方で描いた。電源は 2.7〜5.5 V。SOP (330 mil) 品はブレッドボードに載らない。入手性は確認していない

## LTspice での確かめ

SRAM・74HC245・カウンタの論理は SPICE の対象外で、本文の表とデータシートの値による。アナログの値は 1-1 と同じ `sim/01-cpu-like.cir` で確かめた (実測ではない)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| SRAM 版 (10 kΩ × 45 pF、0.7 V から 3.15 V) | 約 0.38 µs | 0.38 µs | 合う |

</details>

## 出典

自作。74HC163 の伝搬遅延 (CLK → Q が最大 41 ns)・CLR の準備時間 (32 ns)・入力のしきい値・静止電流は、TI の SN74HC163 データシート (SCLS298D) による (1-1 と同じ)。

SRAM の数値:

- AS6C62256 (Alliance Memory、2016 年 3 月、rev 1.2):
  [https://www.alliancememory.com/wp-content/uploads/AS6C62256-23-March-2016-rev1.2.pdf](https://www.alliancememory.com/wp-content/uploads/AS6C62256-23-March-2016-rev1.2.pdf)。
  tAA 55 ns 以下、tOE 30 ns 以下、tOHZ 20 ns 以下、tAW 50 ns 以上、tWP 45 ns 以上、tDW 25 ns 以上、tDH・tWR・tAS 0 ns 以上、
  tWHZ 20 ns 以下、VIL 0.6 V 以下、VIH 2.4 V 以上、VOH 2.4 V 以上 (−1 mA)、VOL 0.4 V 以下 (2 mA)、ICC 最大 45 mA (最短サイクル)、
  電源 2.7〜5.5 V、データ保持電圧 1.5 V 以上、28 ピン 600 mil PDIP (型番 AS6C62256-55PCN)、動作表 (書き込みは CE = L・WE = L)
- SN74HC245 (TI、SCLS131F):
  [https://www.ti.com/lit/ds/symlink/sn74hc245.pdf](https://www.ti.com/lit/ds/symlink/sn74hc245.pdf)。
  出力の保証 ±6 mA (VOH 3.84 V 以上、VOL 0.33 V 以下)、ten 最大 46 ns・tdis 最大 40 ns (25 °C、4.5 V)、静止電流
- 集合抵抗・DIP スイッチ・スライドスイッチの型番や定格、Wavegen で 1 周期だけ出す設定、AS6C62256 の入手性は確認していない
- クロックの上限 (約 2 MHz) は、上のデータシートの値から計算した見積もりで、実測していない
