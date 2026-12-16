# おまけ: Sipeed の wiki を日本語で案内する — Tang Nano 20K・9K に載っている物と、電源のピンの確かめ

[8-2 おすすめの FPGA ボード](../02-recommended-boards.md) のおまけ。題ではないので、目次と進み具合の表には出ない。

Tang Nano の一次の資料は Sipeed の wiki で、英語版と中国語版しかない (2026-12-15 に確かめた)。
ここでは次の 3 つの頁に書かれていることを、この本の言葉と図で書き直した。翻訳ではないので、細かい所は元の頁を見る。

| 元の頁 | 書かれていること |
| --- | --- |
| [Tang Nano 20K](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html) | 仕様・ピン配置図・回路図などの資料・困ったとき |
| [Tang Nano 20K Unbox](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/unbox.html) | 出荷時の動き・書き込みの石 (BL616) の端末・ゲーム機にする手順 |
| [Tang Nano 9K](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html) | 仕様・ピン配置図・始め方・使うときの注意 |

> [!WARNING]
> **図3〜図6 の測定は、実機でしていない。** 電圧の値は資料の値と目安。

## 1. Tang Nano 20K に載っている物

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/02-tang-nano-wiki/plantuml/README-1.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 Tang Nano 20K に載っている物と、つながる FPGA のピン

rectangle "USB-C" as USB
rectangle "BL616\n書き込みと USB シリアル" as BL #E8F0FE
rectangle "MS5351\nクロック 3 本" as MS #E8F0FE
rectangle "27 MHz の発振器" as X #E8F0FE
rectangle "ボタン S1・S2" as KEY #E8F0FE
rectangle "FPGA GW2AR-18\n(中に SDRAM 64 Mbit)" as F #FFF8E1
rectangle "LED 6 個" as LED #E6F4EA
rectangle "RGB LED (WS2812)" as RGB #E6F4EA
rectangle "音のアンプ (MAX98357A)" as AMP #E6F4EA
rectangle "HDMI の口" as HDMI #E6F4EA
rectangle "40 ピンの RGB 液晶の口" as LCD #E6F4EA
rectangle "TF カードの差し込み口" as TF #E6F4EA
rectangle "フラッシュ 64 Mbit" as FL #E6F4EA

USB --> BL
BL --> F : JTAG・UART (69・70 番)
BL --> MS : 周波数の設定
MS --> F : 10・11・13 番
X --> F : 4 番
KEY --> F : 88・87 番
F --> LED : 15〜20 番
F --> RGB : 79 番
F --> AMP : 51・54・55・56 番
F --> HDMI
F --> LCD
F --> TF
F --> FL
@enduml
```

</details>

| 物 | 役と注意 | この本で使う題 |
| --- | --- | --- |
| BL616 | USB から FPGA への書き込み (JTAG) と USB シリアル。MS5351 の周波数も決める | 8-3・8-26 |
| フラッシュ 64 Mbit | 電源を切っても残す書き込みの置き場 | 8-12・15-6 |
| SDRAM 64 Mbit | FPGA の包みの中にある | 15-3 |
| MS5351 | 水晶とは別のクロックを 3 本作る。FPGA を書き直さずに周波数を変えられる | 15-9 |
| LED 6 個・ボタン 2 個 | LED は 0 で点く。ボタンは押すと 1 (8-2) | 8-3・8-4 |
| RGB LED (WS2812) | 1 本の線で色を送る | 15-1 |
| 音のアンプ (MAX98357A) | I2S で受け、ボードの真ん中のパッド 2 つからスピーカーへ出す | 15-10 |
| HDMI・RGB 液晶・TF カード | 口の多くはヘッダのピンと共用 (下の 3) | 8-19・15-5・15-7 |

LUT やブロック RAM の数は 8-2 と 8-25 の表にある。基板の大きさは 22.55 × 54.04 mm。

## 2. Tang Nano 9K に載っている物

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/02-tang-nano-wiki/plantuml/README-2.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図2 Tang Nano 9K に載っている物と、つながる FPGA のピン

rectangle "USB-C" as USB
rectangle "BL702\n書き込みと USB シリアル" as BL #E8F0FE
rectangle "27 MHz の発振器" as X #E8F0FE
rectangle "ボタン S1・S2" as KEY #E8F0FE
rectangle "FPGA GW1NR-9\n(中に PSRAM 64 Mbit)" as F #FFF8E1
rectangle "LED 6 個" as LED #E6F4EA
rectangle "HDMI の口" as HDMI #E6F4EA
rectangle "40 ピンの RGB 液晶の口" as LCD #E6F4EA
rectangle "SPI 液晶の口" as SLCD #E6F4EA
rectangle "TF カードの差し込み口" as TF #E6F4EA
rectangle "フラッシュ 32 Mbit" as FL #E6F4EA

USB --> BL
BL --> F : JTAG・UART (17・18 番)
X --> F : 52 番
KEY --> F : 4・3 番
F --> LED : 10・11・13〜16 番
F --> HDMI : 68〜75 番
F --> LCD
F --> SLCD : 48・49・76・77 番
F --> TF : 36〜39 番
F --> FL
@enduml
```

</details>

20K との主な違いは 4 つ。

- MS5351・WS2812・音のアンプは無い
- SPI 液晶の口がある
- 包みの中のメモリは SDRAM でなく PSRAM (15-2)
- ボタンの向きが逆で、押すと 0。S1 が 4 番、S2 が 3 番 (古い版は印字が逆かもしれない。8-25)

wiki は 9K の使い道を 3 つ挙げている。Verilog の回路を試す、RISC-V などの CPU を載せてマイコンとして使う、その両方を 1 枚で使う。
この本では 1 つ目を第 8 章、2 つ目を第 11 章で扱う。

## 3. つなぐ前に知っておくこと

wiki の注意を、この本の題に合わせて並べ直した。

| すること | 理由 |
| --- | --- |
| ピンの電圧を超えて入れない。20K のヘッダは全部 3.3 V。**9K の IO79〜IO86 は 1.8 V** | 超えるとボードが壊れる (0-3) |
| 触る前に、金属に触れて体の静電気を逃がす | 部品が静電気で壊れる |
| 動いている間、基板に水や金属を触れさせない | 部品のパッドの間が短絡する |
| 液晶の平たいケーブルは、1 番の印を合わせて、奥までまっすぐ差す | ずれると隣のピンにつながる |
| JTAG・MODE・DONE の役のあるピンを、ふつうの入出力に使わない | 書き込みや起動に使うピン |
| **9K の IO68〜IO75 は、ほかに空きがあれば使わない** | HDMI の線と共用で、思ったとおりに動かないことがある |

9K の IO68〜IO75 は、wiki に載っている回路図では、100 nF のコンデンサを通して 49.9 Ω (オーム) の抵抗で 3.3 V へ引き上げた線につながる。
コンデンサがあるので止まった 0 と 1 は出せるが、変わり目には約 50 Ω の負荷がつながったのと同じになる (回路図から読んだことで、測っていない)。

20K で避けるヘッダのピン (FPGA のピン番号で 52・53・75・76・80・85・86) は 8-2 にある。

## 4. 電源のピンを AD3 で測る

部品をつなぐ前に、ヘッダの電源のピンが思った電圧かを測る。FPGA に何も書き込まなくてよく、出荷時のままでできる。
ピンを 1 列数え違えていれば、ここで気づける。

電源は USB-C から入れる。この本の既定の 5 V は USB がボードに入れ、ボードが 3.3 V を作る。
直流の値を読むだけなので、オシロの図は入れない。

### 20K の回路図と実体配線図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/02-tang-nano-wiki/circuit/README-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図3 Tang Nano 20K の 5V と 3V3 を AD3 の Scope で測る
parts:
  U1: tang-nano-20k 8,6
  AD:
    type: device
    at: 13,4.25
    label: AD3 Scope
    pins: ["1+", GND, "1-", "2-", "2+"]
  G1: ground 10,4.9
wires:
  - U1.5V -- AD.1+
  - U1.GND39 -- 10,4
  - 10,4 -- 11.5,4
  - 11.5,4 -- AD.GND
  - 10,4 -- 10,4.9
  - 11.5,4 -- 11.5,4.25
  - 11.5,4.25 -- AD.1-
  - AD.2- -| 11.5,4.25
  - AD.2+ -| 11,7.5
  - U1.3V3_25 -- 11,7.5
```

</details>

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/02-tang-nano-wiki/breadboard/README-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図4 Tang Nano 20K の 5V (10 列) と 3V3 (25 列) を測る。電源は USB
board: half
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  AD:
    type: device
    at: top
    label: AD3 Scope
    pins: ["1+", GND, "1-", "2-", "2+"]
wires:
  - AD.1+ -- a10 orange
  - a11 -- -t11 black
  - AD.GND -- -t13 black
  - AD.1- -- -t15 black
  - AD.2- -- -t17 black
  - AD.2+ -- a25 blue
```

</details>

### 9K の回路図と実体配線図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/02-tang-nano-wiki/circuit/README-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図5 Tang Nano 9K の 5V と 3V3 を AD3 の Scope で測る
parts:
  U1: tang-nano-9k 8,6
  AD:
    type: device
    at: 13,8
    label: AD3 Scope
    pins: ["1+", GND, "1-", "2-", "2+"]
  G1: ground 10.5,8.1
wires:
  - U1.5V -- AD.1+
  - U1.GND -| 10,7.75
  - 10,7.75 -- 10.5,7.75
  - 10.5,7.75 -- 11.5,7.75
  - 11.5,7.75 -- AD.GND
  - 10.5,7.75 -- 10.5,8.1
  - 11.5,7.75 -- 11.5,8
  - 11.5,8 -- AD.1-
  - AD.2- -| 11.5,8
  - AD.2+ -| 11,9
  - U1.3V3 -- 11,9
```

</details>

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/02-tang-nano-wiki/breadboard/README-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図6 Tang Nano 9K の 5V (21 列) と 3V3 (27 列) を測る。電源は USB
board: half
parts:
  U1: tang-nano-9k @ b4
  W1:
    type: usb-cable
    from: U1.USB
  AD:
    type: device
    at: top
    label: AD3 Scope
    pins: ["1+", GND, "1-", "2-", "2+"]
wires:
  - AD.1+ -- a21 orange
  - a26 -- -t26 black
  - AD.GND -- -t23 black
  - AD.1- -- -t24 black
  - AD.2- -- -t25 black
  - AD.2+ -- a27 blue
```

</details>

### 部品とつなぎ方

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Tang Nano 20K か 9K | 1 | 測られるボード |
| — | ブレッドボード (half、30 列) | 1 | 20K は `b10`、9K は `b4` から溝をまたいで挿す |
| — | ジャンパ線 | 1 本 | GND を上の − レールへ |
| W1 | USB-C のケーブル | 1 | PC からの給電。図では PC を省いた |
| AD | Analog Discovery 3 | 1 | Scope の 2 チャネルで直流を読む |

- 橙が 5V、青が 3V3、黒が GND。測る線なので、5V と 3V3 にも赤を使わない
- **線は USB を抜いたままつなぎ、見直してから USB を挿す。** 5V のピンの線が隣の穴に触れると、ボードを壊すおそれがある
- 20K の `5V` の隣 (11 列) は GND。9K の `3V3` の隣 (26 列) も GND。線の先が隣の穴に触れると短絡するので、挿す前に列の番号を見直す

### 計器の設定

| 項目 | 値 |
| --- | --- |
| 計器 | WaveForms の Voltmeter (DC の欄を読む) |
| Channel 1 | 1+ = `5V`、1− = GND |
| Channel 2 | 2+ = `3V3`、2− = GND |

### 見るべき値

穴の後の ( ) は、wiki のピン配置図で見た場所。70・48・72 は FPGA のピン番号で、
図4・図6 でピンの名前の横に出る番号 (ヘッダの並びの番号。図4 は 01〜40、図6 は 01〜48) とは別である。並びの番号はボードに印字されていない。

| ピン | 20K の穴 | 9K の穴 | 値 | 根拠 |
| --- | --- | --- | --- | --- |
| `5V` | a10 (USB-C の側の端。隣は GND) | a21 (70 と 48 の間) | 5 V 前後 | USB の 5 V。口とケーブルで少し下がる |
| `3V3` | a25 (GND と 72 の間) | a27 (HDMI の側の端。隣は GND) | 3.3 V 前後 | ボードの上の電源が作る |

- どちらも 0 V なら、ケーブルと USB の口を見る。`5V` だけ出て `3V3` が出なければ、すぐ USB を抜く
- 思った値と入れ替わっていたら、ボードを挿した列か、向きが違う

## 5. 出荷時の 20K で試せること

20K には、はじめから LiteX という SoC (CPU と周辺の回路) が書き込んである。電源を入れると LED が流れ、115 200 bps でシリアルポートを開くと端末が出る。
手順と実機の出力は [8-3](../03-tang-nano-20k-first-test.md) の手順 1・3、メモリの試験は [8-3 のおまけ](../03-litex-bios/README.md)。

wiki はもう 1 つの端末も紹介している。FPGA でなく、**書き込みの石 BL616 の端末**である。入る所までは手元の 20K で確かめた (2026-12-15)。

1. 同じシリアルポートを開いたまま `Ctrl+x`、`Ctrl+c`、Enter の順に打つ (VS Code の Serial Monitor では 16 進で送る。[15-9 のおまけ](../../15-tang-nano/09-ms5351-clock/README.md))
2. 命令を打つ。途中まで打てば残りを補ってくれる

| 命令 | すること |
| --- | --- |
| `pll_clk` | MS5351 のクロックを見る・変える。使い方は [15-9](../../15-tang-nano/09-ms5351-clock.md) |
| `choose uart` | BL616 と FPGA を UART でつなぐ。はじめはこの状態で、FPGA の端末に戻るときもこれを打つ |
| `choose spi` | BL616 と FPGA を SPI でつなぐ。BL616 が受ける側になる。出荷時の回路には試す物が無い |

### ゲーム機にする

20K には、ファミコン互換の回路 [NESTang](https://github.com/nand2mario/nestang) を載せてゲーム機にする使い方もある。この本では扱わない。
手順は [wiki の Unbox の頁](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/unbox.html) と [Sipeed の例](https://github.com/sipeed/TangNano-20K-example/tree/main/nestang) にある。

## 6. 困ったとき

wiki の「Questions」を、試す順に並べた (20K の頁の内容)。

| 症状 | 試すこと |
| --- | --- |
| PC が書き込みの石を見つけない | USB ハブを通さず PC に直につなぐ → ケーブルを替える → 別の PC で試す → BL616 のファームウェアを更新する。WSL2 なら先に 8-3 の手順 3 |
| シリアルが使えない (Windows) | FTDI のドライバを入れ直す |
| シリアルの字が化け続ける、実際の速さが設定の 4 倍になる | BL616 のファームウェアを更新する |
| openFPGALoader が動かない | BL616 のファームウェアを更新する |

BL616 のファームウェアの更新は [Update debugger](https://wiki.sipeed.com/hardware/en/tang/common-doc/update_debugger.html) の頁にある。
20K は `UPDATE` の印のボタンを押しながら USB を挿して、更新のモードに入れる。
書き込みの石を書き換える作業なので、**ほかの方法で直らないときだけ**にする。

## 7. 資料の場所

| 資料 | 20K | 9K |
| --- | --- | --- |
| 回路図 | [2_Schematic](https://dl.sipeed.com/shareURL/TANG/Nano_20K/2_Schematic) | [2_Schematic](https://dl.sipeed.com/shareURL/TANG/Nano%209K/2_Schematic) |
| 全部の資料 (データシート・寸法図・3D) | [Nano_20K](https://dl.sipeed.com/shareURL/TANG/Nano_20K) | [Nano 9K](https://dl.sipeed.com/shareURL/TANG/Nano%209K) |
| LED を点滅させる手順 | [wiki の led](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/led.html) (この本では 8-4) | [wiki の led](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/examples/led.html) (この本では 8-25) |
| RGB 液晶の手順 | この本の 15-5 | [wiki の rgb_screen](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/examples/rgb_screen.html) |
| メーカーの道具 (Gowin EDA) の入れ方 | [Install the IDE](https://wiki.sipeed.com/hardware/en/tang/common-doc/get_started/install-the-ide.html) | 同じ頁 |
| よくある質問 | [Tang Questions](https://wiki.sipeed.com/hardware/en/tang/common-doc/questions.html) | 同じ頁 |

## 出典

自作。図は wiki の図と写真を使わず、描き起こした。

- 仕様・載っている物・注意・困ったとき: Sipeed の wiki の [Tang Nano 20K](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)・[Tang Nano 20K Unbox](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/unbox.html)・[Tang Nano 9K](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html) (2026-12-15 に読んだ)
- ピンの番号: 同じ頁のピン配置図と、8-2・15-9 の値
- 9K の HDMI の線の 49.9 Ω と 100 nF: Tang Nano 9K の頁の終わりにある回路図の一部
- `UPDATE` のボタン: [Update debugger](https://wiki.sipeed.com/hardware/en/tang/common-doc/update_debugger.html)
