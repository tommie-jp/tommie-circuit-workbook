---
book: fpga
chapter: 8
id: 8-3
title: ボードと書き込みの道具をつなぐ
tier: 50
source: 自作
board: BB
device: FPGA
---

# 8-3 ボードと書き込みの道具をつなぐ

> [!WARNING]
> **この題は実機で組んでいない。** 道具 (OSS CAD Suite) を入れて版を表示するところまでは手元の PC で確かめたが、
> Tang Nano 20K を USB でつないで見つけるところ (`--detect`) は実行していない。

第 8 章から実物の FPGA を使う。最初に、Tang Nano 20K を PC とブレッドボードにつなぎ、
書き込みの道具がボードを見つけるところまでを確かめる。
回路を書き込むのは次の 8-4 で、この題では何も書き込まない。
Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

用意する物は 3 つ。

| 物 | 役 |
| --- | --- |
| Tang Nano 20K | FPGA ボード。USB-C の口と、USB から書き込む回路 (USB-JTAG) が載っている (8-2) |
| USB-C のケーブル | PC とボードをつなぐ。給電と書き込みを 1 本で兼ねる。充電専用のケーブルは使えない |
| OSS CAD Suite | 開いた道具の詰め合わせ。合成 (yosys)・配置配線 (nextpnr)・ビットストリーム作り (Apicula の `gowin_pack`)・書き込み (openFPGALoader) が入っている |

Gowin の道具 (Gowin EDA) でも同じことができる。この本は、第 0〜7 章の Verilator と同じく
コマンドで動かせる開いた道具で進める (8-2 の「開いた道具」の欄)。

## 道具を入れる

OSS CAD Suite は、YosysHQ が日付ごとに出している tgz をほどくだけで使える。
手元では Linux (x64) 用の 2026-10-10 の版を入れた。

```bash
# WSL2 の bash
# https://github.com/YosysHQ/oss-cad-suite-build/releases から自分の OS 用の tgz を取る
tar xzf oss-cad-suite-linux-x64-20261010.tgz
source oss-cad-suite/environment      # この端末の PATH に道具を足す
```

入ったかどうかは、版を出して確かめる。手元の結果を並べる。

```bash
# WSL2 の bash
yosys -V
nextpnr-himbaechel --version
openFPGALoader --Version
```

```text
Yosys 0.69+274 (git sha1 7513f8df8, Release, Clang /usr/bin/clang++ 21.1.8)
"nextpnr-himbaechel" -- Next Generation Place and Route (Version nextpnr-0.11.1-54-g861c57be)
openFPGALoader v1.1.1
```

openFPGALoader が Tang Nano 20K を知っているかは、ボードの一覧で確かめる。

```bash
# WSL2 の bash
openFPGALoader --list-boards | grep tangnano20k
openFPGALoader --list-fpga | grep GW2A
```

```text
tangnano20k                ft2232             Undefined
0x0000081b  Gowin         GW2A            GW2A(R)-18(C)
0x0000281b  Gowin         GW2A            GW2A-55
```

ボードの名前は `tangnano20k`。ボードの上の書き込みの回路は、openFPGALoader からは `ft2232` (FTDI の USB の石) として扱われる。
Tang Nano 20K の FPGA (GW2AR-18) は、一覧の `GW2A(R)-18(C)` の行に当たる (2026-12-14 に openFPGALoader v1.1.1 で出した)。

- Linux では、一般のユーザーが USB の書き込み器を開けるように udev の規則を入れる。
  openFPGALoader の配布物にある `99-openfpgaloader.rules` を `/etc/udev/rules.d/` に写す (手順は openFPGALoader の文書)
- Windows の WSL2 から使うときは、USB の機器を WSL2 に渡す設定 (usbipd-win) が要る。この題では確かめていない

## ボードを見つける

USB-C のケーブルでボードを PC につなぎ、次の 2 つを打つ。

```bash
# WSL2 の bash
openFPGALoader --scan-usb
openFPGALoader -b tangnano20k --detect
```

- `--scan-usb` は、PC につながっている書き込み器を並べる。ボードをつないでいないと `No USB devices found` と出る (手元の PC で確かめた)
- `--detect` は、書き込み器を通して FPGA の型番 (IDCODE) を読む。`GW2A(R)-18(C)` の名前が出れば、ボードと道具がつながっている

**`--detect` は実行していない。** 出る行の形は、つないだときに書き加える。
見つからないときは、ケーブル (充電専用でないか)、udev の規則、WSL2 なら usbipd の設定を順に疑う。

## 回路図

この題ではボードに何も書き込まないので、回路は AD3 との接続だけになる。
8-4・8-5・8-7 は、この接続のまま測る。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/03-connect-board-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 Tang Nano 20K の IO73・IO74 を AD3 の DIO0・DIO1 で読む。GND は共通
parts:
  AD:
    type: device
    at: 4,4
    label: AD3
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-20k 8,6
  G1: ground 5.5,5
  G2: ground 10.5,5
wires:
  - AD.DIO0 -- U1.IO73
  - AD.DIO1 -- U1.IO74
  - AD.GND -| 5.5,5
  - U1.GND39 -| 10.5,5
```

</details>

- U1 のピンの名前は、Sipeed のピン配置図の FPGA のピン番号に `IO` を付けたもの (`IO73` は FPGA の 73 番ピン)。
  左の数 (`01`〜`40`) はヘッダのピンの番号で、FPGA のピン番号とは別である
- IO73 と IO74 は 3.3 V のピン。20K のヘッダのピンは全部 3.3 V (8-2)
- `5V` (40 番) と `3V3_19`・`3V3_25` (19 番・25 番) は電源のピン。この題では何もつながない

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電 |
| — | ブレッドボード (half、30 列) | 1 | ボードが 10〜29 列を覆い、左の 1〜9 列に電池と D<sub>1</sub> を置く |
| — | ジャンパ線 | 8 本 | GND の 3 本、DIO の 2 本、電池の + の 3 本 |
| — | USB-C のケーブル (データの通る物) | 1 | PC とボード |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源。リード線をブレッドボードに挿す |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める |
| AD | Analog Discovery 3 | 1 | Logic で IO73・IO74 を読む (8-4 から) |

電源は教科書の既定の 5 V ではなく **3.3 V** (FPGA のピン)。FPGA のピンに 5 V を入れると壊れるため (0-3)。
ボードは USB-C の 5 V (または電池の約 4.2 V を `5V` のピンへ) で動き、ボードの上で 3.3 V を作る。ブレッドボードの + レールには電池の電圧だけが来る。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/03-connect-board-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 Tang Nano 20K を溝をまたいで挿し、AD3 をつなぐ。電池でも動かせる
board: half
parts:
  U1: tang-nano-20k @ b10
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
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t30 -- -b30 black
  - AD.GND -- -b27 black
  - AD.DIO0 -- i10 green
  - AD.DIO1 -- i11 yellow
```

</details>

- Tang Nano 20K は 2 列のヘッダの間が 8 ピッチ (20.32 mm) ある。ブレッドボードの溝をまたいで、b 行と h 行に挿す (`@ b10`)。
  外側に、上は 1 穴 (a 行)、下は 2 穴 (i 行・j 行) が残る
- 1〜20 番のピンが下の列 (h 行)、21〜40 番が上の列 (b 行)。USB-C は 1 番ピンの側 (左) にある。ボードは 10〜29 列を覆う
- 線は外側の穴から取る。c〜g 行の穴はボードの基板の下になるので使わない
- GND (39 番) は上の列の 11 列。a11 から上の − レールへ上げ、30 列で上と下の − レールをつなぐ
- 線の色: 黒は GND だけ。緑と黄は AD3 の DIO。赤は電池からボードの `5V` までの + だけ
- ピンヘッダの付いていない品は、先にヘッダを半田付けする。ヘッダが曲がっていると 2 列が同時に入らない

### 電池で動かす

書き込んだあとのボードは、PC から外して単 3 電池 3 本 (4.5 V) でも動かせる。第 8 章から先の題の実体配線図は、どれもこの配線を描き込んである。
書き込みと PC との UART には USB-C のケーブルが要るので、電池は書き込んだ回路を PC から離して動かすときに使う。

- 電池の + は 1 列 (`a1`) へ入れ、ショットキーダイオード D<sub>1</sub> (1N5819。`b1` がアノード、帯の側のカソードが `b5`) を通して
  上の + レール (`a5` から) へ。+ レールからボードの `5V` (40 番ピン、10 列) へ赤の線を下ろす。電池の − は上の − レールへ。
  D<sub>1</sub> は USB-C のケーブルの絵を避けて b 行に置いた
- **D<sub>1</sub> は、USB のケーブルと電池を同時につないだとき、USB の 5 V が電池へ流れ込むのを止める** (01-circuits 11-11 で Pico 2 の VSYS に入れたのと同じ考え)。
  電池の 4.5 V は D<sub>1</sub> で 0.3 V ほど下がり、`5V` には約 4.2 V が入る (計算値)。USB をつなぐと USB の 5 V のほうが高いので、ボードは USB から電気を取る
- 上の + レールに来るのは約 4.2 V で、FPGA の IO (3.3 V) より高い。**+ レールから IO のピンへ線を引かない** (0-3)
- **`5V` のピンから入れた電気でボードが動くか、4.2 V でボードの中の電源 (3.3 V ほか) が出るかは確かめていない**。
  動かないときは、ニッケル水素電池 4 本 (4.8 V) に替えるか、USB-C から給電する
- ブレッドボードを流れるのはボードの電流 (100 mA 前後の見込み。測っていない) だけで、ブレッドボードの範囲 (1 穴 200 mA・全体 500 mA) に収まる

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ボードの名前 (図3・図4)</summary>

9K (8-2) も同じ形で挿せる。ヘッダの列の間が 9 ピッチ (22.8 mm) なので b 行と i 行に挿し、ボードが 24 列ぶんと長いので full (63 列) のブレッドボードの 1 列から挿して、右の 28〜32 列に電池とダイオードを置く。
20K の IO73・IO74 (1 番・2 番ピン) の場所には、9K では IO38・IO37 が来る。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/03-connect-board-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図3 Tang Nano 9K の IO38・IO37 を AD3 の DIO0・DIO1 で読む。GND は共通
parts:
  AD:
    type: device
    at: 1,3.8
    label: AD3
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-9k 8,6
  G1: ground 3.5,4.8
  G2: ground 10.5,9
wires:
  - AD.DIO0 -| 5,3.24
  - U1.IO38 |- 5,3.24
  - AD.DIO1 -| 5.5,3.48
  - U1.IO37 |- 5.5,3.48
  - AD.GND -| 3.5,4.8
  - U1.GND -| 10.5,9
```

</details>

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/03-connect-board-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図4 Tang Nano 9K で組むとき。AD3 は 1 番・2 番ピン (IO38・IO37) へ
board: full
parts:
  U1: tang-nano-9k @ b1
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky c28 c31 1N5819 cap=below:1,0
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a28 red
  - BAT.- -- -t29 black
  - a31 -- +t31 red
  - +t18 -- a18 red
  - a23 -- -t23 black
  - -t32 -- -b32 black
  - AD.GND -- -b29 black
  - AD.DIO0 -- j1 green
  - AD.DIO1 -- j2 yellow
```

</details>

- 向かいに挿せる組は a↔h・b↔i・c↔j の 3 つで、b↔i なら外側に 1 穴 (a 行・j 行) が残る。c〜h 行の穴はボードの基板の下になる
- 1〜24 番のピンが下の列 (i 行)、25〜48 番が上の列 (b 行)。`5V` は 31 番 (18 列)、`GND` は 26 番 (23 列) で、20K と場所が違う
- **右の列の `IO79`〜`IO86` は 1.8 V** なので、この本の測る線には使わない (0-3)。IO38・IO37 は 3.3 V
- 電池の + は `a28` から D<sub>1</sub> (`c28` がアノード、`c31` がカソード) を通して + レールへ、+ レールから `5V` (`a18`) へ。− レールは 32 列で上下をつなぐ
- ボードの名前は `tangnano9k` (`openFPGALoader -b tangnano9k --detect`。未実行)。FPGA の一覧では `GW1N(R)-9C` の行 (`0x0100481b`) に当たる
- 8-4 から先の題を 9K で組むときは、制約ファイルの `IO_LOC` の番号を 9K の物にする (クロック・ボタン・LED・USB シリアルの番号の違いは 8-2 の表と 8-25)

</details>

## 計器の設定

この題では何も書き込まないので、ピンの出力は決まっていない。Logic の図は 8-4 から載せる。
ここでは配線を確かめるだけにする。

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0・DIO1 を Enable。DIO は 3.3 V。GND を共通にする (0-4) |

## 見るべき値

| 確かめること | 見るべき値 | 分かること |
| --- | --- | --- |
| `openFPGALoader --scan-usb` | 書き込み器が 1 つ出る (目安) | USB のケーブルと PC の設定が通っている |
| `openFPGALoader -b tangnano20k --detect` | `GW2A(R)-18(C)` の名前 (目安。未実行) | 書き込み器の先に FPGA がいる |
| GND の線 | テスタで AD3 の GND と a11 の間が導通 (目安) | 8-4 からの測定の基準が共通になっている |

実機でつないだら、`--detect` の出力をこの表に書き加える。

## シミュレーションでの確かめ (対象外)

道具の入れ方と、ボードをブレッドボードに挿す手順の題で、Verilog が無い。ボードの実機と OSS CAD Suite の入れ直しが前提で、
この環境の道具 (yosys 0.33・Verilator 5.042) では確かめられない。

## 出典

自作。

- Tang Nano 20K のピン配置・列の間隔: Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html) のピン配置図と寸法図
- Tang Nano 9K のピン配置・列の間隔・1.8 V のピン: Sipeed の [Tang Nano 9K のページ](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html) のピン配置図と寸法図
- OSS CAD Suite: [YosysHQ/oss-cad-suite-build](https://github.com/YosysHQ/oss-cad-suite-build) の Releases
- openFPGALoader のボード名と udev の規則: [openFPGALoader](https://github.com/trabucayre/openFPGALoader) のリポジトリ (`99-openfpgaloader.rules`) と `--list-boards` の出力
- 開いた道具が Tang Nano 9K・20K に対応していること: [Apicula](https://github.com/YosysHQ/apicula) の README
