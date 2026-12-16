---
book: fpga
chapter: 16
id: 16-8
title: LiteEth を 20K に載せる — トランス入りの RJ45 で絶縁し、ping・Etherbone・TFTP 起動
tier: 300
source: 受信回路は 16-3 (番外 5-3) を、トランス入りの RJ45 に合わせて直した。SoC は LiteX と LiteEth の LiteEthPHY10BASET で組んだ。台本は自作
board: PF
device: FPGA
---

# 16-8 LiteEth を 20K に載せる — トランス入りの RJ45 で絶縁し、ping・Etherbone・TFTP 起動

> [!WARNING]
> **この題は実機で組んでいない。** LiteEth に付いている 10BASE-T の PHY の試験 (8 件) を手元で走らせて通し、
> この題の SoC を Tang Nano 20K 向けに開いた道具 (Yosys・nextpnr・apicula) で合成・配置配線し、ビットストリームまで作った。
> 書き込み、ルータとのリンク、ping・Etherbone・TFTP の確かめは実行していない。
> キットの中点 (TD-TCT・RD-TCT) の扱いと送信の振幅は見積りで、測っていない。図2 のキットの列の間と基板の位置は写真からの目安。

16-1〜16-7 では、10BASE-T の PHY から ARP・ping・UDP までを、自分の Verilog で 1 つずつ作った。
この題では同じ仕事を **LiteEth** (LiteX のイーサネットの部品) に任せる。LiteEth には、FPGA のピンで直接 10BASE-T を出す PHY
`LiteEthPHY10BASET` があり、ピンと RJ45 の間に置く物は 16-1・16-3 と同じ抵抗と 74HC14 で済む。
ボードは SDRAM のある **Tang Nano 20K** にする。TFTP で送ったプログラムを置く主記憶が要るためで、LiteX の入れ方は [8-27](../08-fpga-board/27-litex-soc.md) にある。

もう 1 つ変える所がある。RJ45 を、**パルストランスの入った秋月のキット (109374)** にする。16-1〜16-7 の RJ45 (105404) はトランスが無く、
FPGA のピンが LAN のケーブルに直につながっていた。この題の SoC はネットワークの機器として PC やスイッチにつなぐので、ここで絶縁する。

## ねらい

1. **トランス入りの RJ45 で絶縁する。** PoE の 48 V や機器の間の電位差が、FPGA のピンに届かないようにする
2. **LiteEth の SoC を作る。** CPU (VexRiscv)・SDRAM・LiteEth を載せた SoC を、台本 1 本 (`sim/08-liteeth-soc.py`) で作る
3. **3 つのことを試す。** 回路が答える ping、PC から SoC の中を読み書きする Etherbone、BIOS が TFTP でプログラムを取ってくる起動 (netboot)

## LiteEth が動くとできること

LiteEth を載せると、FPGA の SoC がネットワークの機器になる。この題の SoC で使える物を並べる。

| できること | 何をするか | 答える所 | この題で |
| --- | --- | --- | --- |
| ARP・ping | IP アドレスを持ち、`ping` に答える | 回路 (LiteEth の ICMP)。CPU は使わない | 試す |
| Etherbone | PC から UDP で SoC のバスを読み書きする。レジスタ (CSR) もメモリも読める | 回路。CPU が止まっていても動く | 試す |
| TFTP 起動 (netboot) | BIOS が PC の TFTP サーバからプログラムを取ってきて、主記憶に置いて走らせる | CPU (BIOS) | 試す |
| LiteScope | FPGA の中に置いたロジックアナライザの波形を、Etherbone で PC に吸い上げる | 回路 | 名前だけ |
| 自分のプログラムの UDP | C から LiteEth の MAC を使って、UDP を送受信する | CPU | 名前だけ |
| Linux を TFTP で起こす | `boot.json` で OpenSBI・カーネル・DTB をまとめて取ってくる (第 13 章の SoC) | CPU (BIOS) | 名前だけ |

### Etherbone — SoC の中を PC からのぞく

Etherbone は、SoC の中のバス (Wishbone) を UDP に載せた物。PC から「この番地を読め・書け」とパケットで頼むと、
FPGA の中の回路がバスを動かして答える。**ソフトの CPU を通らない**ので、CPU が動いていなくても、CPU を積まない SoC でも使える。
8-27 で使った `serialboot` の端末とは別の道で、USB シリアルの代わりに LAN を使う。

- CSR (LED・タイマ・PHY の状態など、SoC の部品の制御と状態のレジスタ) を名前で読み書きする。ファームを書かずに試せる
- SDRAM や SRAM の中身を、PC から直接読み書きする
- 同じことを USB シリアルでする `uartbone` もある。Etherbone はそれのイーサネット版

### TFTP 起動 — LiteEth 版の serialboot

8-27 の `serialboot` は、PC で作ったプログラムを USB シリアルで主記憶へ送って走らせた。`netboot` は同じ事を LAN でする。
BIOS が TFTP のクライアントになり、PC の TFTP サーバから `boot.bin` を取ってきて、主記憶 (`0x40000000`) の先頭に置いて飛ぶ。

- ビットストリームそのものは送れない。FPGA への書き込みは、今までどおり USB (`openFPGALoader`)
- 電源を入れた BIOS は、serialboot → フラッシュ → ROM → SD カード → **net** の順に試す。何もしなくても最後に TFTP を試す
- `boot.json` を置けば、複数のファイルを別々の番地に置ける (Linux なら 3 つ)。無ければ `boot.bin` を探す
- 速さの見積り: 115 200 bps の serialboot は 1 秒に約 10 KB (8-27)。TFTP は 1,024 バイトずつ確かめながら送り、
  10 Mb/s の線の上では 1 区切りが約 0.94 ms (データのフレーム 1,082 バイト・確かめのフレーム 72 バイト・フレームの間)。
  上限は約 1.1 MB/s で、BIOS の処理の時間のぶん下がる (計算。測っていない)

## 16-1〜16-7 と何が違うか

| 見る所 | 16-1〜16-7 | 16-8 |
| --- | --- | --- |
| PHY | 自分の Verilog (マンチェスター・リンクパルス・受信) | LiteEth の `LiteEthPHY10BASET` |
| ARP・ping・UDP | 自分の状態機械 (16-5・16-6) | LiteEth の UDP/IP の回路 |
| ボード | Tang Nano 9K | Tang Nano 20K (SDRAM 8 MB を主記憶に) |
| クロック | 60 MHz | 60 MHz (SoC 全体のクロックを 60 MHz にして、PHY もそれで動かす) |
| RJ45 | 105404 (トランス無し) | 109374 (トランス入り) |
| 受信のバイアス | 終端の中点 (51 Ω × 2) | トランスの中点 RD-TCT。終端は 100 Ω 1 本 |

`LiteEthPHY10BASET` の作りは、16-1〜16-3 とほとんど同じ考えでできている。送信はピン 2 本の差動とリンクパルス (NLP)、
受信は 60 MHz 以上で標本化して真ん中の変わり目を拾う。違いは、受信の極性が逆でも自分で直すことと、`link_up` (リンクパルスかフレームが来ているか) を CSR で読めること。
クロックは 20 MHz の倍数で 60 MHz 以上と決まっていて、20K の 27 MHz から 60 MHz がちょうど作れる (16-1 の表。PLL は `IDIV_SEL=8`・`FBDIV_SEL=19`・`ODIV_SEL=16`)。

## トランス入りの RJ45 キット (109374)

キットの中の RJ45 は TAIMAG の RJLD-260YC1 (10/100BASE-TX 用)。データシートの値を並べる。

| 見る所 | 値 |
| --- | --- |
| 絶縁 | チップの側と RJ45 の側の間 2,250 V DC、RJ45 の側と GND の間 2,000 V DC |
| 中の終端 | RJ45 の側の中点を、抵抗と高耐圧のコンデンサでシャーシへ (使わない 2 対も含めて) |
| 一次側のインダクタンス | 350 µH (マイクロヘンリー) 以上 (100 kHz) |
| 挿入損失 | 1.2 dB 以下 (1〜100 MHz) |
| LED | 緑と黄の 2 個 |
| 端子 | CN1: RD+・RD−・TD+・TD−・GREEN-A・GREEN-C。CN2: RD-TCT・TD-TCT・GND・GND・YELLOW-A・YELLOW-C |

端子の名前はチップの側から見た名前で、TD を送り、RD で受ける (MDI。RJ45 のピン 1・2 で送り、3・6 で受ける)。16-1〜16-3 と同じ向きなので、送信と受信の回路の向きはそのまま使える。

トランスが入って変わる所は 3 つ。

1. **送信の中点 TD-TCT は 100 nF で GND に落とす。** FPGA のピンは電圧で線を動かすので、中点に直流をかける必要は無く、交流だけ GND に返す。
   電圧で動かす PHY の IC と同じ扱いにした (見積り。この組み合わせで波形を測っていない)
2. **受信のバイアスはトランスの中点 RD-TCT に入れる。** トランスの二次側は直流的に浮いているので、中点を 1.65 V にすれば RD+・RD− が 1.65 V を中心に振れ、
   74HC14 のしきい値 (1.2 V と 1.9 V ほど) をまたぐ。16-3 で「受信の電圧が電源の外に出る」と書いた心配は、トランスで無くなる
3. **直流が通らないので、長い H に弱い。** 47 Ω × 2 と相手の終端 100 Ω で、一次側の 350 µH の時定数は 350 µH ÷ 194 Ω ≈ 1.8 µs。
   リンクパルス (100 ns) とフレームの終わりの TP_IDL (300 ns ほど) はこれより十分短い。マンチェスター符号は直流の成分が 0 なので、トランスとは相性が良い

送信の振幅は、巻数比を 1:1 とみれば 16-1 と同じ 1.45〜1.70 V で、挿入損失でわずかに下がる (データシートに巻数比の数は無く、「matched turns ratio」とだけある。見積り)。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/16-ethernet-10base-t/circuit/08-liteeth.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 20K と 10BASE-T の線路のあいだに、トランス入りの RJ45 キット (109374) を置く
parts:
  J1:
    type: device
    at: 2,4
    label: 109374 CN1
    pins: [GREEN-A, GREEN-C, TD+, TD-, RD+, RD-]
    turn: mirror
  J2:
    type: device
    at: 2,8.5
    label: 109374 CN2
    pins: [RD-TCT, TD-TCT, GND]
    turn: mirror
  U1: tang-nano-20k 18,6
  R6: resistor 6,1.5 8,1.5 330
  G1: ground 5,2.25
  R1: resistor 6,3 8,3 47
  R2: resistor 9,4.25 11,4.25 47
  R3: resistor 6.5,4.5 6.5,6 100
  U2D: not 12,6 74HC14
  V1: vcc 7,6.75 3.3V
  R4: resistor 7,6.75 7,8.25 1k
  R5: resistor 7,8.25 7,9.75 1k
  G2: ground 7,9.75
  C1: capacitor 5.5,8.5 5.5,9.75 100n
  G3: ground 5.5,9.75
  G4: ground 3.75,9.75
  G5: ground 16.5,9.25
wires:
  - J1.GREEN-A -- 3.25,3.5
  - 3.25,3.5 -- 3.25,1.5
  - 3.25,1.5 -- 6,1.5
  - 8,1.5 -- 19.5,1.5
  - U1.IO42 -| 19.5,1.5
  - J1.GREEN-C -- 3.75,3.75
  - 3.75,3.75 -- 3.75,2.25
  - 3.75,2.25 -- 5,2.25
  - J1.TD+ -- 4.25,4
  - 4.25,4 -- 4.25,3
  - 4.25,3 -- 6,3
  - 8,3 -- 16.25,3
  - U1.IO73 -| 16.25,3
  - J1.TD- -- 9,4.25
  - 11,4.25 -- 15.75,4.25
  - U1.IO74 -| 15.75,4.25
  - J1.RD+ -- 6.5,4.5
  - J1.RD- -- 5.5,4.75
  - 5.5,4.75 -- 5.5,6
  - 5.5,6 -- 6.5,6
  - 6.5,6 -- U2D.in
  - U2D.out -- 16.75,6
  - U1.IO77 -| 16.75,6
  - J2.RD-TCT -- 7,8.25
  - J2.TD-TCT -- 5.5,8.5
  - J2.GND -- 3.75,8.75
  - 3.75,8.75 -- 3.75,9.75
  - U1.GND20 -| 16.5,9.25
notes:
  - text 7.3,8.05 small left: 中点 1.65 V
  - text 9,1.25 small: リンクの LED (キットの緑)
  - text 9,2.75 small: 送信 (U1 から R1・R2 を通って J1 へ)
  - text 8.5,5.75 small: 受信
  - text 1,10.75 small left: +3.3V は U1 の 3V3 (並び 19) から取る
  - text 1,11.25 small left: U2 (74HC14) の 14 番は 3.3 V、7 番は GND。そばに 100 nF (図2 の C2) を置く
  - text 1,11.75 small left: 使わない入力は 1A・2A・3A を GND に、5A・6A を 3.3 V に
  - text 1,12.25 small left: J1 と J2 は同じキットの両側の端子。J2 の GND はキットのシールドで、回路の GND につなぐ
```

</details>

| 部品 | 値 | 備考 |
| --- | --- | --- |
| U1 | Tang Nano 20K | IO73 = `td_p`、IO74 = `td_n` (`DRIVE=24`)、IO77 = `rx`、IO42 = `link_up`。4 本とも 3.3 V のピン (8-25)。ヘッダの IO75 (並び 03) は BL616 の起動の切り替えなので使わない (8-2) |
| J1・J2 | 秋月 パルストランス内蔵モジュラージャックDIP化キット ([109374](https://akizukidenshi.com/catalog/g/g109374/)) | 中は RJLD-260YC1。J1 は CN1、J2 は CN2 (同じ基板の両側の端子) |
| R1・R2 | 47 Ω | 送信の直列抵抗。16-1 と同じ |
| R3 | 100 Ω | 受信の終端。中点はトランスの RD-TCT から取るので、16-3 の 51 Ω × 2 を 1 本にした |
| R4・R5 | 1 kΩ | 3.3 V を 2 つに分けて 1.65 V を作り、RD-TCT に入れる |
| C1 | 100 nF (セラミック) | TD-TCT を交流だけ GND へ |
| U2 | 74HC14 (3.3 V) | 4 番め (9 番 → 8 番) で RD− を反転する。向きが逆でも PHY が直す。16-3 の 3 番めから替えたのは、図2 で 8 番の出力を IO77 の真上から下ろせるため |
| C2 | 100 nF (セラミック) | U2 の電源のバイパス。図1 には書かず、図2 に置く |
| R6 | 330 Ω | キットの緑の LED。(3.3 V − 約 2 V) ÷ 330 Ω ≈ 4 mA (LED の順電圧はキットの資料に無く、見積り) |
| 電源 | USB-C 5 V → 20K の 3.3 V | 回路は 3.3 V で動く。PC の USB から給電する |

- 部品は新しく 9 個 (抵抗 6・コンデンサ 2・IC 1) とキット。16-3 から R3a・R3b を R3 1 本に、RJ45 をキットに替えた形
- **PoE のスイッチにつないでも、48 V はトランスの向こう側で止まる。** ただし作っている途中は、壊れたフレームを出し続けても困らないよう、使っていないルータで試す

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/16-ethernet-10base-t/perfboard/08-liteeth.svg)

<details><summary>図の元 (perf フェンス)</summary>

```perf
# ユニバーサル基板の実体配線図 (tommie-fence の perf フェンス)
title: 図2 20K とトランス入りの RJ45 キット (9×7 cm 横置き、部品面)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
parts:
  U1: tang-nano-20k v3 r180
  W1:
    type: usb-cable
    from: U1.USB
    size: small
  J1: sip6 o24 r90 109374-CN1 blue
  J2: sip6 g24 r90 109374-CN2 blue
  R6: resistor s23 v23 330
  R2: resistor p22 s22 47
  R1: resistor v21 v17 47
  R3: resistor p19 s19 100
  U2: dip14 k16 74HC14
  C2: capacitor/ceramic h14 h12 100n
  R4: resistor c15 c18 1k
  R5: resistor c19 c22 1k
  C1: capacitor/ceramic e20 e22 100n
wires:
  # リンクの LED: GREEN-A → R6 → IO42 (r3)。x 列を下りて 1 行を左へ。GREEN-C は 25 行から右の端を下りて GND39 (u3) へ
  - o23 -- s23 green
  - v23 -- x23 green
  - x23 -- x1 green
  - x1 -- r1 green
  - r1 -- r3 green
  - o24 -- p24 black
  - p24 -- p25 black
  - p25 -- y25 black
  - y25 -- y2 black
  - y2 -- u2 black
  - u2 -- u3 black
  # 送信: TD- → R2 → IO74、TD+ → R1 → IO73 (TD+ は 21 行で TD- の線を跨ぎ、R1 は v 列に立てる)
  - o22 -- p22 white
  - s22 -- u22 white
  - u22 -- u11 white
  - o21 -- v21 orange
  - v17 -- v11 orange
  # 受信: RD+ と RD- の間に R3。RD- は 18 行を通って U2 の 4A (9 番) へ
  - o19 -- p19 yellow
  - o20 -- s20 blue
  - s20 -- s19 blue
  - s19 -- s18 blue
  - s18 -- p18 blue
  - p18 -- p16 blue
  # 4Y (8 番) → IO77
  - q16 -- q17 purple
  - q17 -- r17 purple
  - r17 -- r11 purple
  # GND: U2 の 7 番と使わない 1A・2A・3A を 12 行で束ね、3.3 V の線を跨いで b 列へ。GND20 (c11) も b 列へ
  - q12 -- q13 black
  - o12 -- o13 black
  - m12 -- m13 black
  - k12 -- k13 black
  - q12 -- o12 black
  - o12 -- m12 black
  - m12 -- k12 black
  - k12 -- h12 black
  - h12 -- e12 black
  - e12 -- e13 black
  - e13 -- b13 black
  - c11 -- c12 black
  - c12 -- b12 black
  - b12 -- b13 black
  - b13 -- b22 black
  # 3.3 V: 3V3 (並び 19、d11) から 14 行で U2 の 14 番と使わない 5A・6A へ。d15 から R4 へ
  - d11 -- d14 red
  - d14 -- h14 red
  - h14 -- h16 red
  - h16 -- k16 red
  - k16 -- k17 red
  - k17 -- l17 red
  - l17 -- n17 red
  - l17 -- l16 red
  - n17 -- n16 red
  - d14 -- d15 red
  - d15 -- c15 red
  # キットの中点: RD-TCT に R4 (3.3 V から) と R5 (GND へ)、TD-TCT に C1
  - c18 -- c19 brown
  - c19 -- g19 brown
  - g20 -- e20 gray
  - g22 -- e22 black
  - e22 -- c22 black
  - c22 -- b22 black
notes:
  - mark p21 orange
  - mark p22 white
  - mark r14 purple
  - mark x15 green
  - mark f12 black
  - text l-1 black: 橙の丸 (P21) はオシロの 1+ (TD+)、白の丸 (P22) は 1- (TD-)。どちらも R1・R2 の J1 の側
  - text l-2 black: 紫の丸 (R14) はロジアナの DIO0 (IO77)、緑の丸 (X15) は DIO1 (IO42)、黒の丸 (F12) は GND
unused: [J2.YELLOW-C, J2.YELLOW-A, J2.GND2, U2.1Y, U2.2Y, U2.3Y, U2.5Y, U2.6Y]
```

</details>

- **電源は PC の USB から。** 図の右の USB ケーブルを U1 の口に挿し、3.3 V は U1 の 3V3 (並び 19、d11) から赤い線で、GND は GND20 (c11) から黒い線で取る。
  キットの緑の LED の陰極 (GREEN-C) だけは、右の端を下りて U1 の GND39 (u3) へつなぐ
- **キット (J1・J2) は口を基板の上の縁へ向けて挿す。** CN1 (J1) を o 列に、CN2 (J2) を 8 穴左の g 列に、どちらも 1 番を上にそろえる。
  キットの基板 (22.1 × 22.1 mm、厚み 1.3 mm、DIP12。秋月の [109375](https://akizukidenshi.com/catalog/g/g109375/) の値) は CN1 から CN2 の側へ張り出し、ジャックの口は 1 番の端にある。
  **列の間 (8 穴、約 20.3 mm) と基板の中心のずれ (約 2.5 mm) は写真からの目安**で、秋月の資料にもジャックのデータシートにも書かれていない。挿す前にキットを基板に当てて、CN2 の列が g 列に来るかを確かめる
- 右の端の黒い線 (GREEN-C から GND39 へ、y 列) と緑の線 (R6 から IO42 へ、x 列) は、図では USB ケーブルの下に隠れる所がある。ケーブルは基板から浮いているので、組むのに差し支えない。
  緑の LED はキットの上の端にあり、U1 の下の列のピン (GND39・IO42) へ行く道は U1 の USB の口の側を回るほかに無いため (別の線を跨ぐより素直)。
  IO42 は U1 の下の列の並び 36 で、緑の線は 1 行を左へ回って r3 に入る
- 線が交わるのは 3 か所 (TD+ の線が 21 行で TD− の線を、GND の線が 13 行で 3.3 V の線を、緑の線が 2 行で黒の線を跨ぐ)。どれも被覆線で上を渡す
- 74HC14 の使わない入力 (1A・2A・3A) は 12 行の GND に、(5A・6A) は 17 行の 3.3 V に落とす。浮かせると入力が中途の電位で揺れ、電流が増える
- 信号は 10 MHz なので、ブレッドボードでなくユニバーサル基板に組む (16-1 と同じ理由)。送信の R1・R2 から J1 までの線は短く、2 本をそろえる

## SoC を作る

LiteEth の 10BASE-T の PHY は、LiteX の Release 2026.08 には**入っていない** (2026-12 の開発中の版で入った)。
8-27 の入れ方 (`--tag=2026.08`) では足りないので、版を固定せずに入れる。

```bash
# WSL2 の bash
. ~/litex/bin/activate
cd ~/litex-src
python3 litex_setup.py --update
python3 -c "from liteeth.phy.serial.baset import LiteEthPHY10BASET; print('ok')"
```

台本 `sim/08-liteeth-soc.py` は、litex-boards の 20K の定義 (`sipeed_tang_nano_20k`) に次を足した物。

```python
SYS_CLK_FREQ = 60e6  # 27 MHz x 20 / 9: exact. A multiple of 20 MHz for the PHY.

        # 10BASE-T PHY, clocked from sys (60 MHz).
        self.ethphy = LiteEthPHY10BASET(
            pads      = platform.request("baset"),
            clk_freq  = SYS_CLK_FREQ,
            refclk_cd = "sys",
        )

        # Etherbone (hardware) + the CPU's MAC (BIOS netboot) on the same PHY.
        self.add_etherbone(
            phy              = self.ethphy,
            ip_address       = "192.168.1.50",
            with_ethmac      = True,
            ethmac_local_ip  = "192.168.1.51",
            ethmac_remote_ip = "192.168.1.100",
        )
```

- SoC 全体のクロックを 60 MHz にして、PHY もそれで動かす (`refclk_cd="sys"`)。PLL を 1 つで済ませた。litex-boards の既定は 48 MHz
- `with_ethmac=True` で、1 つの PHY を Etherbone (回路、192.168.1.50) と CPU の MAC (BIOS、192.168.1.51) が分け合う。TFTP のサーバは 192.168.1.100 と決めてある
- 送信の 2 本は `DRIVE=24` (16-1 と同じ理由)。`link_up` は IO42 からキットの緑の LED へ

```bash
# WSL2 の bash (台本を置いたフォルダ 06-fpga/16-ethernet-10base-t/sim で)
python3 08-liteeth-soc.py --toolchain=apicula --build
python3 08-liteeth-soc.py --toolchain=apicula --load
```

手元の PC では、ビルドに 5 分 6 秒かかった。結果は下の表 (道具は 8-3 の 2 の組み合わせ)。

| 見る所 | 結果 |
| --- | --- |
| nextpnr の使った量 | LUT4 13,610 / 20,736 (65 %)・DFF 8,347 / 15,552 (53 %)・BSRAM 37 / 46 (80 %)・rPLL 1 / 2・IOB 36 / 66 |
| 60 MHz の最高の周波数の見積り | 69.78 MHz (PASS at 60.00 MHz) |
| BIOS | 35.88 KiB (ROM の 28 %) |

- **60 MHz への余裕は 1〜3 割しかない。** 同じ合成の結果を `--seed` 1〜8 で配置し直すと 67.36〜78.18 MHz だった (8 回とも PASS)。ビルドし直すだけでも LUT4 の数と周波数が少し動く。
  LiteX は nextpnr に `--timing-allow-fail` を付けるので、**60 MHz に届かなくてもビルドは止まらない。** ビルドの出力の最後の `Max frequency` が PASS かを自分で見る
- **開いた道具で 20K に SoC 全体を載せて動いた記録は、まだ見当たらない。** 「UART が出なかった」という報告がある ([litex-boards#618](https://github.com/litex-hub/litex-boards/issues/618))。
  BIOS の端末が出なければ、`--toolchain=apicula` を外して Gowin EDA で作る (8-27)
- `--load` は SRAM に書くので、USB を挿し直すと出荷時の LiteX に戻る
- BSRAM の 80 % は、BIOS の ROM (128 KiB)・SRAM・LiteEth の送受信の場所 (2 KB × 4) と、SDRAM の手前の L2 キャッシュで使っている

## 動かす

PC は**線で**ルータにつなぎ、PC の IP アドレスを 192.168.1.100 にする。WSL2 は既定の NAT で LAN に直に出ないので、ping と TFTP は LAN の口を持つ Linux の PC で打つ (Etherbone も同じ)。
BIOS の端末は 8-27 と同じく `litex_term /dev/ttyUSB1` で開いておく。

### 1. リンクと ping

ケーブルを挿すと、ルータのポートの LED と、キットの緑の LED (`link_up`) が点く。

```bash
# Linux の PC の bash (WSL2 は既定の NAT で LAN に直に出ないため)
ping -c 4 192.168.1.50
```

答えるのは LiteEth の回路で、CPU は関わらない。

### 2. Etherbone で CSR を読み書きする

`litex_server` を PC で立て、Etherbone の口 (UDP の 1234 番) とつなぐ。`litex_cli` は SoC の番地の表 `csr.csv` を使うので、ビルドのフォルダで打つ。

```bash
# Linux の PC の bash (ビルドのフォルダ build/sipeed_tang_nano_20k で。端末 1)
litex_server --udp --udp-ip=192.168.1.50
```

```bash
# Linux の PC の bash (同じフォルダで。端末 2)
litex_cli --ident
litex_cli --regs --filter ethphy
litex_cli --write ctrl_scratch 0x12345678
litex_cli --read ctrl_scratch
```

- `--ident` は SoC の名前 (`LiteX SoC on Tang Nano 20K` と作った日時) を、SoC の中の ROM から読む
- `ethphy_status` は、0 ビットめが `link_up`、1 ビットめが受信の極性の反転 (74HC14 で 1 回反転しているので、向きの組み合わせで 0 にも 1 にもなる)
- `ctrl_scratch` は読み書きできるだけのレジスタ。書いた値が読めれば、PC から SoC のバスまでの道が通っている

### 3. TFTP で自分の C を起こす

8-27 の `main.c` (素数を数えて時間を出す) を、この SoC 向けに作り直す。`csr.h` の番地が SoC ごとに違うので、作り直しが要る。

```bash
# WSL2 の bash (sim のフォルダで)
sh ../../08-fpga-board/27-litex/build-myapp.sh build/sipeed_tang_nano_20k
```

手元では `myapp/myapp.bin` (3,808 バイト) ができた。TFTP なら 1,024 バイトの区切りで 4 つ。

PC に TFTP のサーバを入れ、できた `myapp/myapp.bin` を `boot.bin` の名前で置く。

```bash
# Linux の PC の bash (WSL2 は既定の NAT で LAN に直に出ないため)
sudo apt install tftpd-hpa
sudo cp myapp.bin /srv/tftp/boot.bin
```

BIOS の端末で `reboot` と打つか、`netboot` と打つ。

```text
litex> netboot
Booting from network...
Local IP: 192.168.1.51
Remote IP: 192.168.1.100
Booting from boot.json...
Booting from boot.bin...
```

`boot.json` は置いていないので見つからず、続けて `boot.bin` を取りに行く。届けば `Liftoff!` と `Hello from my C on LiteX (sys_clk 60000000 Hz)` が出るはず
(上の行は BIOS のソースの `printf` の並び。実機の出力ではない)。

## 計器の設定

計器は Analog Discovery 3。

| 見る物 | 計器 | 当てる所 |
| --- | --- | --- |
| 受信を戻した線 | Logic DIO0 (3.3 V) | U1 の IO77 (U2 の 8 番。図2 の紫の丸) |
| リンク | Logic DIO1 | U1 の IO42 (`link_up`。図2 の緑の丸) |
| 送信の差動 | Scope 1+・1− | R1 と R2 の J1 の側 (図2 の橙と白の丸。チップの側。ケーブルの側はキットの中で触れない) |

**オシロとロジアナの画面の図は載せない。** 線の上の形はリンクパルスもフレームも 16-1・16-3 と同じで、
トランスの有り無しで波形がどう変わるかは番外 5-6 (計画) の題にする。この題で見る物は PC の端末の字。

## 見るべき値

計算値と道具の値。実機で測っていない。

| 何を | 値 | 根拠 |
| --- | --- | --- |
| PHY のクロック | 60.000 MHz (27 MHz × 20 ÷ 9) | 合成の PLL の設定 |
| 配置配線の余裕 | 69.78 MHz の見積りで 60 MHz に PASS | nextpnr |
| 回路の大きさ | LUT4 65 %・BSRAM 80 % | nextpnr |
| ping に答える IP | 192.168.1.50 (回路)。192.168.1.51 (BIOS) は BIOS がネットワークを扱っている間だけ | 台本と BIOS のソース |
| Etherbone の口 | UDP の 1234 番 | LiteX の既定 |
| `link_up` | 最初のリンクパルス (16 ± 8 ms ごと) で 1、来なくなって 150 ms で 0 | PHY のソース (`LiteEthPHY10BASETLinkMonitor`) |
| TFTP の速さの上限 | 約 1.1 MB/s (serialboot の 115 200 bps の約 100 倍) | 1,024 バイトずつの計算 |
| 送信の差動の振幅 | 1.45〜1.70 V (巻数比 1:1 とみて) | 16-1 の計算 |
| 受信の中点 | 1.65 V | R4・R5 |

## 動かないとき

まとまりごとに確かめる。

1. **BIOS の端末が出るか** — 出なければネットワークより前。8-27 と litex-boards#618 (開いた道具の件) を見る
2. **緑の LED (`link_up`) が点くか** — 点かなければ受信。74HC14 の出力 (IO77) にリンクパルスの H (100 ns ほど) が 16 ms ごとに来るかを Logic で見る。来なければ R3〜R5 と RD-TCT の配線
3. **ルータのポートの LED が点くか** — 点かなければ送信。IO73・IO74 と R1・R2、TD-TCT の C1
4. **ping が返るか** — 返らなければ IP の組。PC が 192.168.1.0/24 にいるか
5. **netboot で `boot.bin` が取れるか** — 取れなければ PC の IP (192.168.1.100) と TFTP のサーバ、PC のファイアウォール (UDP 69 番)

## シミュレーションでの確かめ (対象外を含む)

LiteX と LiteEth は開発中の版 (litex 9c11392・liteeth 2530a2e・litex-boards 1a13586e、2026-12-11 の物)、
Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29)、Python 3 で走らせた (SoC のビルドは 2026-12-17 に回し直した)。

LiteEth に付いている PHY の試験 (`test/test_10baset.py`) を `python3 -m unittest` で走らせ、8 件が通った (43 秒)。

<details><summary>結果の表</summary>

| 項目 | 試験の中身 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 送信のフレーム | マンチェスターの形と TP_IDL の長さ (250〜400 ns) | ok | 合った |
| 送信のリンクパルス | 幅 100 ns、周期 | ok | 合った |
| 送信のデータ切れ | MAC からのデータが途切れたとき | ok | 合った |
| 受信のクロック | 60・100・125 MHz で標本化して全フレームを戻す | ok | 合った |
| 受信の周波数のずれ | ±500 ppm (規格の ±100 ppm の 5 倍) | ok | 合った |
| 受信の揺れ | 60 MHz で ±5 ns、100 MHz で ±10 ns | ok | 合った |
| 受信の極性の反転 | RD+ と RD− が逆 | ok | 合った |
| MAC を通した折り返し | 送信を受信に戻して MAC まで通す | ok | 合った |
| この題の SoC の配置配線 | 60 MHz を満たす | 69.78 MHz (PASS at 60.00 MHz)。`--seed` 1〜8 で 67.36〜78.18 MHz | 合った |
| 使った量 | 20K に入る | LUT4 65 %・BSRAM 80 % | 合った |
| 制約ファイル | 送信の 2 本が `DRIVE=24` | `IO_PORT "baset_td_p" IO_TYPE=LVCMOS33 DRIVE=24;` など | 合った |
| 8-27 の `main.c` の作り直し | この SoC の `csr.h` で通る | `myapp.bin` 3,808 バイト | 合った |
| BIOS の IP の定数 | 192.168.1.51 と 192.168.1.100 | `soc.h` の `LOCALIP` `REMOTEIP` | 合った |

</details>

確かめていない数: ルータとのリンク、ping・Etherbone・TFTP が通ること、TFTP の速さ、送信の振幅、キットの LED の電流、開いた道具で作った SoC が実物で動くこと (実機が要る)。

## 出典

送信と受信の回路は 16-1・16-3 (番外 5-2・5-3)。SoC は [LiteX](https://github.com/enjoy-digital/litex) と [LiteEth](https://github.com/enjoy-digital/liteeth) で組んだ。
LiteEth の 10BASE-T の PHY (`liteeth/phy/serial/baset.py`) は [fpga4fun の 10BASE-T](https://www.fpga4fun.com/10BASE-T.html) の方式による。
キットは [秋月 109374](https://akizukidenshi.com/catalog/g/g109374/) とそのデータシート (RJLD-260YC1)。台本は自作。

参考: [litex-boards#618](https://github.com/litex-hub/litex-boards/issues/618) (20K と開いた道具の報告)、
[RFC 1350 (TFTP)](https://www.rfc-editor.org/rfc/rfc1350)
