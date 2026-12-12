---
book: fpga
chapter: 9
id: 9-13
title: 外の IC とのセットアップ — 入出力の遅れ
tier: 200
source: 自作
board: BB
device: FPGA
---

# 9-13 外の IC とのセットアップ — 入出力の遅れ

> [!WARNING]
> **この題は実機で組んでいない。** 合成・配置配線・ビットストリーム作りまで手元の PC で通し、74HC595 の**仮の値のモデル**を
> Icarus Verilog で動かした。書き込みと AD3 での測定はしていない。ピンと配線の遅れ (2 ns・3 ns) は決めた値で、
> 「見るべき値」の実測の欄は空けてある。

9-3〜9-10 の窓 (セットアップとホールド) は、FPGA の**中**の FF どうしの話で、道具が調べてくれた。
FPGA のピンから**外の IC** へ信号を出すときは、相手の IC の FF にも窓がある。道具はそこまで知らない
(9-9 のとおり、この道具は `set_output_delay` を受け付けない)。データシートの数を読んで、**自分で足し算する**。

この題では、Tang Nano 9K から 74HC595 (8 ビットのシフトレジスタ、7-8) へ 8 ビットを送り、同時に 74HC595 の QH' (9 番) から
前の 8 ビットを読み戻す。出す側の窓 (SER のセットアップ) と、受ける側の遅れ (SRCLK から QH' まで) の 2 つを数で確かめる。

## 説明

- 74HC595 は SRCLK (11 番) の立ち上がりで SER (14 番) を取り込む。SER は立ち上がりの**セットアップ時間前**から止まっていなければならない
- [SN74HC595 のデータシート](https://www.ti.com/lit/ds/symlink/sn74hc595.pdf) (SCLS041J) の SN74HC595 (−40〜85 °C) の欄は、
  セットアップ (SER before SRCLK↑) が V<sub>CC</sub> = 2 V で 125 ns・4.5 V で 25 ns、ホールドは 0 ns。
  **3.3 V の値は載っていない**ので、遅いほうの 2 V の値で見積もる (目安)
- SER と SRCLK を**同じクロックの同じ立ち上がりで変える**と、74HC595 の入口では SER と SRCLK がほぼ同時に変わる。
  どちらが先に着くかは、ピンと配線の遅れの差 (数 ns) で決まり、どちらでも窓を破る
- 正しい出し方は、**SER を SRCLK の立ち下がりで変える** (SPI のモード 0、7-4)。SRCLK を 27 MHz の 16 分周 (1.6875 MHz) にすると、
  SER が変わってから立ち上がりまで半周期 = 296.3 ns ある
- 戻りの QH' は、74HC595 の中で SRCLK の立ち上がりから t<sub>pd</sub> (2 V で最大 200 ns) 遅れて変わる。FPGA はそれを次の立ち上がりで読む (592.6 ns 後)

## Verilog

全文は `sim/13-io-delay.v`。1 ビットを 16 クロックに分け、0〜7 で SRCLK を L、8〜15 で H にする。要の所だけ抜き出す。

```verilog
// hc595_tx.v (抜き出し)  EARLY = 1 が正しい出し方、0 が悪い例
            if (ph == 4'd0) begin
                srclk <= 1'b0;
                if (EARLY) ser <= sh[7];              // 立ち下がりで変える: 立ち上がりまで 296 ns ある
            end
            if (ph == 4'd8) begin
                srclk <= 1'b1;
                if (!EARLY) ser <= sh[7];             // 悪い例: 立ち上がりと同時に変わる
                rx <= {rx[6:0], qh};                  // QH' は前の立ち上がりから 592 ns たっている
            end
```

8 ビットを送り終えると RCLK (12 番) を 296 ns だけ H にし、74HC595 の出力の段へ写す。
最上位 `top_io` (`sim/13-io-delay-top.v`) は 75.9 µs (マイクロ秒) ごとに 0xA5 と 0x3C を交互に送り、読み戻した値の上 6 ビットをボードの LED に出す。
ピンは SER が IO39、SRCLK が IO37、RCLK が IO36、QH' が IO38 (入力)。制約は `sim/13-io-delay.cst`。

## テストベンチ

`sim/13-io-delay-model.v` は 74HC595 のモデルで、窓 (セットアップ 125 ns) を破ると取り込んだビットを X にし、QH' を 200 ns 遅らせて出す
(データシートの 2 V の値)。テストベンチ `sim/13-io-delay-tb.v` は 0xA5、0x3C の順に送り、ピンと配線の遅れを線ごとに 2 ns か 3 ns と置いて (仮の値)、3 通りを比べる。

| 回路 | 出し方 | SER の遅れ | SRCLK の遅れ |
| --- | --- | --- | --- |
| 正しい側 | 立ち下がりで変える (EARLY = 1) | 3 ns | 2 ns |
| 悪い側 A | 立ち上がりと同時 (EARLY = 0) | 3 ns (1 ns 遅れて着く) | 2 ns |
| 悪い側 B | 立ち上がりと同時 (EARLY = 0) | 2 ns (1 ns 早く着く) | 3 ns |

```bash
# WSL2 の bash
iverilog -g2012 -Wall -o io.out hc595_tx.v hc595_model.v tb_io.v
vvp -n io.out
```

```text
正しい側: Q = 3c、読み戻し a5、窓を破った 0 回
悪い側 A: Q = 9e、読み戻し 52、窓を破った 0 回
悪い側 B: Q = x0x111x0、窓を破った 10 回
正しい側の、SER から SRCLK の立ち上がりまでの最小 295.3 ns
```

- 正しい側は 0x3C が入り、前に送った 0xA5 が QH' から戻った。SER から立ち上がりまでは 296.3 ns から配線の差 1 ns を引いた 295.3 ns
- 悪い側 A は窓を破らない (SER が立ち上がりの**後**に変わり、ホールド 0 ns は守れた) が、どのビットも**前のビット**を取り込んだ。
  0x3C を右へ 1 つずらして前の 1 を入れた 0x9E になり、読み戻しも 0xA5 が 1 つずれた 0x52 になった
- 悪い側 B は、SER が変わったビットで毎回セットアップを破った (16 ビット中 10 回)。モデルではそのビットが X になった。実物では 0 か 1 か決まらない
- **同じ回路が、配線の 1 ns の差で、ずれるか壊れるかの 2 通りに分かれる。** どちらもシミュレーションの遅れ 0 の世界では見えない

## 合成と配置配線

OSS CAD Suite の Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63 (`--freq 27`)・gowin_pack (Apicula 0.35.dev3) で通した (書き込みは未実行)。
LUT4 69・ALU 24・DFF 40・IOB 11。`Max frequency` は 168.95 MHz (PASS at 27.00 MHz)。
**この数は FPGA の中の経路だけ**で、ピンから 74HC595 までの遅れは入っていない。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/circuit/13-io-delay.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図3 IO39・IO37・IO36 から 74HC595 へ、9 番を IO38 へ戻す
parts:
  U1: tang-nano-9k 6,6 mirror
  QH: port 9.5,1.6
  G2: ground 3,10
  U2: ic 17,7 74HC595
  QH: port 20,9
  V1: vcc 17,3 3.3V
  G1: ground 17,12
  AD:
    type: device
    at: 8,13
    label: AD3
    pins: [DIO2, DIO0, DIO1, DIO3, GND]
    turn: mirror
  QH: port 10.5,15
  G3: ground 9.5,15.5
wires:
  - U1.IO38 -- 9.5,1.6
  - U1.IO39 -- 12,2.8 -- 12,6.5
  - 12,6.5 |- U2.SER
  - U1.IO37 -- 11.5,2 -- 11.5,7
  - 11.5,7 |- U2.SRCLK
  - U1.IO36 -- 11,2.4 -- 11,7.5
  - 11,7.5 |- U2.RCLK
  - U1.GND -| 3,10
  - U2.QH' |- 20,9
  - U2.VCC |- 17,3
  - U2.SRCLR |- 17.5,3
  - 17,3 -- 17.5,3
  - U2.GND |- 17,11
  - U2.OE |- 17.5,11
  - 17.5,11 -- 17,11 -- 17,12
  - AD.DIO2 -| 11,7.5
  - AD.DIO0 -| 11.5,7
  - AD.DIO1 -| 12,6.5
  - AD.DIO3 -| 10.5,15
  - AD.GND -| 9.5,15.5
style:
  pitch: 1.2
```

</details>

- 図3の IO39 の線は、IO37・IO36 の線と交わるが、つながっていない (点が無い)。AD3 の DIO0〜DIO2 の線も同じ
- 74HC595 の SRCLR (10 番) は 3.3 V に固定してクリアしない。OE (13 番) は GND に固定して出力を常に出す (7-18 と同じ)

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 9K (GW1NR-9) | 1 | FPGA ボード。USB-C から給電と書き込み |
| U2 | 74HC595 (SN74HC595N など。16 ピン DIP) | 1 | 外の IC。8 ビットのシフトレジスタ |
| C1 | 0.1 µF (積層セラミック) | 1 | 74HC595 の電源のパスコン |
| — | ブレッドボード (full、63 列) | 1 | |
| — | ジャンパ線 | 19 本 | 信号 4 本、電源と GND 9 本、AD3 5 本、電池の + を `5V` へ渡す 1 本 |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3) |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める |
| AD | Analog Discovery 3 | 1 | Logic で SRCLK・SER・RCLK・QH' を読む |

電源は教科書の既定の 5 V ではなく **3.3 V** (Tang Nano 9K の 3V3)。FPGA のピンに 5 V を入れないため (0-3)。
74HC595 はデータシートの電源電圧の範囲が 2〜6 V なので 3.3 V で動く。AD3 の DIO は 3.3 V にそろえる (0-4)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/breadboard/13-io-delay-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図4 Tang Nano 9K の j1〜j4 と 74HC595 をつなぎ、AD3 は j 行で読む
board: full
parts:
  U1: tang-nano-9k @ b1
  U2: dip16 @ e30 r180 74HC595
  C1: capacitor/ceramic h37 h39 100n
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky c29 c26 1N5819 cap=below:1,0
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO3, DIO0, DIO2, DIO1, GND]
wires:
  - BAT.+ -- a29 red
  - BAT.- -- -t32 black
  - a26 -- a18 red [v-60, h-160, v60]
  - a24 -- +t24 red
  - a23 -- -t23 black
  - +t63 -- +b63 red
  - -t63 -- -b63 black
  - j4 -- g35 yellow [v12, h10, v64, h440, v-146]
  - j2 -- i32 green [v12, h10, v80, h507, v-122]
  - j3 -- h33 orange [v12, h10, v72, h474, v-134]
  - j1 -- i30 blue [v12, h10, v88, h546, v-110]
  - j37 -- +b37 red
  - j31 -- +b31 red
  - j34 -- -b34 black
  - a30 -- -t30 black
  - j39 -- -b39 black
  - AD.DIO3 -- j30 blue
  - AD.DIO0 -- j32 green
  - AD.DIO2 -- j33 orange
  - AD.DIO1 -- j35 yellow
  - AD.GND -- -b41 black
notes:
  - text: + レールは 3V3 の 3.3 V (74HC595 の電源)。電池の約 4.2 V は + レールを通さず、D1 から 5V のピン (a18) へ直に入れる
```

</details>

- Tang Nano 9K は 9-2 と同じ `@ b1` で、下の列 (j 行) の 1〜4 列が IO38・IO37・IO36・IO39。上の列の 23 列が GND、24 列が 3V3
- 74HC595 は 7-18 と同じく溝をまたぎ、切り欠きを右にして `@ e30 r180`。下の列に 9 番 QH' (30 列)〜16 番 VCC (37 列)、上の列の 30 列が 8 番 GND
- 信号の線は Tang Nano 9K の j 行からブレッドボードの下へ出て、ボードの右の 26〜29 列から上がる (QH' 青・SRCLK 緑・RCLK 橙・SER 黄)。
  AD3 の線も同じ色で、74HC595 の側の j 行 (30・32・33・35 列) に挿す
- C1 は VCC (37 列) と GND に落とした 39 列の間 (h37・h39)。信号は 1.6875 MHz で、ブレッドボードの範囲 (3 MHz 以下) に収まる
- 電池の配線は 8-3 と同じ考え (D<sub>1</sub> は USB と電池を同時につないだときの逆流止め) だが、**+ レールはこの図では 3V3 の 3.3 V なので、電池の約 4.2 V を混ぜない**。
  電池の + は 29 列 (`a29`) へ入れ、D<sub>1</sub> (`c29` がアノード、帯の側のカソードが `c26`) を通して、`a26` から `5V` (31 番ピン、`a18`) へ赤の線で直に渡す。
  この線は + レールの上を越えるが、レールの穴には挿さない
- **`5V` のピンから入れてボードが動くかは確かめていない** (8-3)。書き込みには USB-C のケーブルが要る

### Tang Nano 20K で組むとき

20K は `@ b10` で挿し、左の 1〜9 列を電池とダイオードに空ける (8-3 の図3)。ボードが 29 列まで来るので、74HC595 は 5 列右へずらして `@ e35 r180` にした。
ほかの配線の考えは図4 と同じで、+ レールは 3V3 (25 番ピン、25 列)、電池は D<sub>1</sub> から `5V` (40 番ピン、`a10`) へ直に入れる。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/breadboard/13-io-delay-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図5 20K で組むとき。1〜4 番ピン (IO73・IO74・IO75・IO85) を 74HC595 へ
board: full
parts:
  U1: tang-nano-20k @ b10
  U2: dip16 @ e35 r180 74HC595
  C1: capacitor/ceramic h42 h44 100n
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky b1 b5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO3, DIO0, DIO2, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- a10 red [v-10, h100, v10]
  - a25 -- +t25 red
  - a11 -- -t11 black
  - +t63 -- +b63 red
  - -t63 -- -b63 black
  - j13 -- g40 yellow [v12, h10, v64, h360, v-146]
  - j11 -- i37 green [v12, h10, v80, h427, v-122]
  - j12 -- h38 orange [v12, h10, v72, h394, v-134]
  - j10 -- i35 blue [v12, h10, v88, h466, v-110]
  - j42 -- +b42 red
  - j36 -- +b36 red
  - j39 -- -b39 black
  - a35 -- -t35 black
  - j44 -- -b44 black
  - AD.DIO3 -- j35 blue
  - AD.DIO0 -- j37 green
  - AD.DIO2 -- j38 orange
  - AD.DIO1 -- j40 yellow
  - AD.GND -- -b46 black
notes:
  - text: + レールは 3V3 の 3.3 V (74HC595 の電源)。電池の約 4.2 V は + レールを通さず、D1 から 5V のピン (a10) へ直に入れる
```

</details>

| 信号 | 9K のピン | 20K のピン |
| --- | --- | --- |
| `clk` (ボードの 27 MHz) | 52 | 4 (8-25) |
| `qh` (74HC595 の QH' から、DIO3) | ヘッダ 1 番 = IO38 | ヘッダ 1 番 = IO73 |
| `srclk` (DIO0) | ヘッダ 2 番 = IO37 | ヘッダ 2 番 = IO74 |
| `rclk` (DIO2) | ヘッダ 3 番 = IO36 | ヘッダ 3 番 = IO75 |
| `ser` (DIO1) | ヘッダ 4 番 = IO39 | ヘッダ 4 番 = IO85 |
| `led_n[0]`〜`led_n[5]` (板の LED) | 10・11・13・14・15・16 | 15・16・17・18・19・20 (8-25) |
| 3V3 (74HC595 の電源) | 25 番ピン (24 列) | 25 番ピン `3V3_25` (25 列) |

制約ファイルで替わるのは `IO_LOC` の 11 行。置き場は `sim/13-io-delay-20k.cst`。

```text
IO_LOC "clk" 4;
IO_LOC "qh" 73;
IO_LOC "ser" 85;
IO_LOC "srclk" 74;
IO_LOC "rclk" 75;
IO_LOC "led_n[0]" 15;
IO_LOC "led_n[1]" 16;
IO_LOC "led_n[2]" 17;
IO_LOC "led_n[3]" 18;
IO_LOC "led_n[4]" 19;
IO_LOC "led_n[5]" 20;
```

- 合成・配置配線は 8-25 の 20K の 3 手 (`synth_gowin -family gw2a`・`GW2AR-LV18QN88C8/I7`・`gowin_pack -d GW2A-18C`) で通した。
  LUT4 69・ALU 24・DFF 40・IOB 11、`Max frequency` 338.64 MHz (27 MHz で PASS)。書き込みは未実行
- 20K のピンの遅れは 9K と同じとは限らない。この題の 2 ns・3 ns は決めた値で、どちらの板でも測って書く

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0 (SRCLK)・DIO1 (SER)・DIO2 (RCLK)・DIO3 (QH') を Enable。DIO は 3.3 V |
| 時間軸 | 600 ns/div (窓 6 µs)。1 回の送り (8 ビット = 4.74 µs と RCLK) が入る |
| 標本化 | 125 MS/s (1 標本 8 ns)。SRCLK の 1.6875 MHz の 74 倍 |
| トリガ | DIO0 (SRCLK) の立ち上がり。窓の左端を −500 ns にして、送る前の SER の変化を見せる |

## Logic に見えるはずの画面

テストベンチの正しい側の 2 回目 (0x3C を送り、0xA5 が戻る) を、最初の SRCLK の立ち上がりを 0 にして描いた (シミュレーションの値)。
QH' の遅れはモデルの 200 ns (2 V の最大) で、3.3 V の実物はもっと短いはず。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/logic/13-io-delay.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図6 SER は SRCLK の立ち上がりの 296 ns 前に変わる。QH は前の 0xA5 を返す
device: ad3
time: 600ns/div
start: -500ns
sample: 125MHz
signals:
  SRCLK: dio0 edges -500ns=0 0s=1 296.3ns=0 592.6ns=1 888.9ns=0 1185.2ns=1 1481.5ns=0 1777.8ns=1 2074.1ns=0 2370.4ns=1 2666.7ns=0 2963ns=1 3259.3ns=0 3555.6ns=1 3852ns=0 4148.3ns=1 4407.5ns=0
  SER:   dio1 edges -500ns=1 -296.3ns=0 888.9ns=1 3259.3ns=0
  RCLK:  dio2 edges -500ns=0 4444.6ns=1 4740.9ns=0
  QH:    dio3 edges -500ns=1 202ns=0 794.6ns=1 1387.2ns=0 2572.4ns=1 3165ns=0 3757.6ns=1 4350.3ns=0
cursors: [-148ns, 148ns]
trigger: SRCLK rising at 0s
```

</details>

## 見るべき値

シミュレーションの値と計算値。実測の欄は測って書く。データシートの数は SN74HC595 (−40〜85 °C) の 2 V と 4.5 V の欄 (3.3 V の欄は無い)。

| 項目 | データシート (2 V / 4.5 V) | この回路 | どこで得たか |
| --- | --- | --- | --- |
| セットアップ (SER → SRCLK↑) | 125 / 25 ns 以上 | 296.3 ns (− 配線の差)。図6の ΔX = 296 ns | 計算値とシミュレーション。**実測は測って書く** (8 ns 刻み) |
| ホールド (SRCLK↑ → SER) | 0 / 0 ns 以上 | 296.3 ns (次の立ち下がりまで変えない) | 計算値 |
| SRCLK の H・L の幅 | 100 / 20 ns 以上 | 296.3 ns (最後のビットの H だけ 259.3 ns) | シミュレーション |
| SRCLK↑ → RCLK↑ | 94 / 19 ns 以上 | 296.3 ns (4148.3 ns → 4444.6 ns) | シミュレーション |
| クロック周波数 | 5 / 25 MHz 以下 | 1.6875 MHz | 計算値 |
| QH' の遅れ (SRCLK↑ → QH') | 200 / 40 ns 以下 | FPGA が読むのは 592.6 ns 後 (余裕 392 ns 以上) | 計算値。**実測は測って書く** |
| 読み戻した値 | — | 0x3C を送ると 0xA5 が戻る | シミュレーション。実機は LED で見る |

この表から、SRCLK はもっと速くできることも読める。2 V の値で一番厳しいのはセットアップ (半周期 ≥ 125 ns) で、4 MHz まで。
ただし、ブレッドボードに出す信号は 3 MHz 以下にする (README)。速くするなら、悪い例のように「同じ立ち上がりで変える」設計に戻さないこと。

## シミュレーションでの確かめ

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (Verilator 5.042、`-Wall`、`top_io`) | 警告 0 件 | 0 件 (`-Wno-DECLFILENAME` を足した。LED に出さない `rx` の下 2 ビットと `busy` は `lint_off` で囲んだ) | 合った |
| テストベンチ (Icarus Verilog 12.0、`-Wall`) | 本文の `text` の 4 行 | 同じ | 合った |
| 図6 の時刻 | SRCLK・SER・RCLK・QH' の変わり目 | VCD の値から 5796.4 ns を引いた (0.1 ns に丸めた) | 合った |
| 合成と配置配線 | LUT4 69・ALU 24・DFF 40・IOB 11、168.95 MHz | 同じ | 合った |
| `gowin_pack` | ビットストリームができる | `.fs` ができた | 合った |
| 20K (`sim/13-io-delay-20k.cst`) | 合成・配置配線・ビットストリームが通る | LUT4 69・ALU 24・DFF 40・IOB 11、338.64 MHz (PASS at 27.00 MHz)、`.fs` ができた | 合った |
| データシートの数 | 表のとおり | SCLS041J の 6.6 Timing Requirements と 6.7 の表を読んだ | 合った |

確かめていない数: 3.3 V での 74HC595 の窓と遅れ (データシートに無い。2 V の値で見積もった)、Tang Nano 9K のピンの遅れ、実機の波形。

## 出典

自作。74HC595 の窓と遅れは [SN74HC595 のデータシート](https://www.ti.com/lit/ds/symlink/sn74hc595.pdf) (Texas Instruments、SCLS041J、2021 年 10 月改訂) の 6.6・6.7 の表による。
ピンの並びと SRCLR・OE の固め方は 7-18。

参考: [Serial Peripheral Interface (Wikipedia)](https://en.wikipedia.org/wiki/Serial_Peripheral_Interface)、[Icarus Verilog](https://steveicarus.github.io/iverilog/)
