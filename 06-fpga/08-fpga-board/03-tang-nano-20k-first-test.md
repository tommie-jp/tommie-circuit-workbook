---
book: fpga
chapter: 8
id: 8-3
title: Tang Nano 20K が届いたら — 道具を入れ、出荷時の動き・書き込み器・LED とボタンを確かめる
tier: 50
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-17
---

# 8-3 Tang Nano 20K が届いたら — 道具を入れ、出荷時の動き・書き込み器・LED とボタンを確かめる

> [!WARNING]
> **この題は一部しか実機で通していない。** 道具 (OSS CAD Suite) を入れて版を出すところ、出荷時の LiteX の端末 (手順 1)、
> USB の接続と FPGA の検出 (手順 3)、SRAM への書き込みと LED・ボタンの動き (手順 5) は実機で通した (2026-12-12)。
> 出荷時に LED が流れるか (手順 1)、ブレッドボードに挿した配線 (手順 4)、Logic での測定と電池での動作 (手順 5・6) は確かめていない。
> 「見るべき値」は、実機の欄に書いた物のほかは計算値と資料の値で、測った値ではない。

第 8 章から実物の FPGA を使う。Tang Nano 20K を買ったら、自分の回路を載せる前に**ボードが壊れていないか**を確かめる。
後で動かない原因を「自分の Verilog」と「ボード」に分けるためである。確かめは軽い順に 6 つ。

1. **USB をつなぐだけ** — 出荷時に入っている回路で LED が流れるか
2. **道具を入れる** — 合成から書き込みまでの開いた道具 (OSS CAD Suite)
3. **PC から見つける** — 書き込み器 (BL616) の先に FPGA が見えるか
4. **ブレッドボードに挿す** — 第 8 章から先の題で使う挿し方と、AD3・電池のつなぎ方
5. **自己テストを書き込む** — 発振器・LED 6 個・ボタン 2 個と、LED につながるヘッダの 6 本を見る
6. **USB を抜く** — ヘッダの `5V` に入れた電池でボードが動くか

**ボードが先に届いたら、第 0〜7 章を読む前にこの題だけ先に進めてよい。** 第 0〜7 章で作った物は使わない。
手順 5 の書き込みは台本 1 本で打てる。中で打つ合成・配置配線・ビットストリーム作り・書き込みの 4 手の意味は、次の 8-4 で読む。
AD3 の Logic で測る所 (手順 5) だけは、3.3 V の決まり (0-3) と Logic のつなぎ方 (0-4) を先に読む。

HDMI・SDRAM・RGB LED・TF カード・スピーカーはこの題で見ない (第 15 章の各題が確かめになる)。出荷時に入っている LiteX の SoC を自分で組むのは 8-27。
Tang Nano 9K で組むときは、手順 4 の「Tang Nano 9K で組むとき」を開く (8-2)。9K は出荷時の回路もボードの LED のピンも違うので、手順 1・5・6 は 20K だけで書いた。
オシロの図は入れない (見るのは 0 か 1 かと順序なので、Logic の図にする)。

コマンドは Windows 11 の WSL2 (Ubuntu) で打つ。コマンドの枠の 1 行目に、打つ所を `# WSL2 の bash` か `# Windows の PowerShell` と書いた。Linux の PC なら、bash の枠だけを打ち、PowerShell の枠は飛ばす。

用意する物は次の 3 つ。ブレッドボード・電池・AD3 は手順 4 の「部品」の表にある。

| 物 | 役 |
| --- | --- |
| Tang Nano 20K | FPGA ボード。USB-C の口と、USB から書き込む回路 (BL616。USB-JTAG と USB シリアルを兼ねる) が載っている (8-2) |
| USB-C のケーブル | PC とボードをつなぐ。給電と書き込みを 1 本で兼ねる。充電専用のケーブルは使えない |
| OSS CAD Suite | 開いた道具の詰め合わせ。合成 (yosys)・配置配線 (nextpnr)・ビットストリーム作り (Apicula の `gowin_pack`)・書き込み (openFPGALoader) が入っている |

Gowin の道具 (Gowin EDA) でも同じことができる。この本は、第 0〜7 章の Verilator と同じく
コマンドで動かせる開いた道具で進める (8-2 の「開いた道具」の欄)。

## 1. USB をつないで出荷時の動きを見る

USB-C のケーブルで PC につなぐ。ピンヘッダの付いていない品は、ブレッドボードに挿す前でもこの確かめはできる。

- Sipeed の開封のページによると、出荷時の回路は LiteX (FPGA の中に作った小さなコンピュータ。下の「LiteX とは」) で、**電源を入れると LED が流れる**
- 同じページによると、PC にシリアルポートが現れ、115 200 bps で開くと LiteX の端末が出る。`leds 62` と打つと LED が 1 個だけ点く。端末が出るところまでは手元でも確かめた (下の「例: VS Code の Serial Monitor で…」)
- LED が流れなければ、ケーブル (充電専用でないか) と USB の口を替える。フラッシュを書き換えた品は流れないので、手順 2・3 へ進む

### LiteX とは

[LiteX](https://github.com/enjoy-digital/litex) は、FPGA の中に CPU・メモリ・UART・タイマーなどを並べた小さなコンピュータ (SoC) を組み立てる、オープンソースの道具 (BSD-2-Clause)。

- 20K の出荷時の回路は、LiteX に付いている 20K 向けの定義から作ってある。この定義に、LED 6 個を順に流す回路 (`LedChaser`) が入っている。手順 1 で LED が流れるのはこの回路
- 端末は LiteX の BIOS の物。`leds` は LED のレジスタに値を書くコマンドで、62 は 2 進の 111110。LED は 0 で点くので 1 個だけ点く (LiteX のソースからの読みで、実機では見ていない)
- LiteX を PC に入れて SoC を自分で作り、自分の C を載せるのは 8-27

## 2. 道具を入れる

Yosys・nextpnr・gowin_pack・openFPGALoader がそれぞれ何をする道具かは [0-12](../00-tools/12-fpga-tool-roles.md) にまとめた。

[OSS CAD Suite の Release](https://github.com/YosysHQ/oss-cad-suite-build/releases) は毎日出る。この本は **回路を作る道具 (Yosys・nextpnr・gowin_pack・openFPGALoader) を `2026-12-20` の版、シミュレータ (Verilator・Icarus Verilog) を `2026-10-14` の版**で確かめた。
Linux (WSL2 を含む) なら、次の 2 段で入る。1 段めは 2026-10-14 の版を丸ごと入れる。Windows 用 (`oss-cad-suite-windows-x64-….tgz`) もある (この題では試していない)。

```bash
# WSL2 の bash
wget https://github.com/YosysHQ/oss-cad-suite-build/releases/download/2026-10-14/oss-cad-suite-linux-x64-20261014.tgz
tar xzf oss-cad-suite-linux-x64-20261014.tgz
source oss-cad-suite/environment      # この端末の PATH に道具を足す
```

2 段めは、2026-12-20 の版の回路を作る道具だけを呼ぶ小さなスクリプトを作り、`PATH` の前に置く。

```bash
# WSL2 の bash (上と同じフォルダで)
wget https://github.com/YosysHQ/oss-cad-suite-build/releases/download/2026-12-20/oss-cad-suite-linux-x64-20261220.tgz
mkdir oss-20261220 fpga-20261220
tar xzf oss-cad-suite-linux-x64-20261220.tgz -C oss-20261220
for t in yosys yosys-abc yosys-config nextpnr-himbaechel gowin_pack gowin_unpack openFPGALoader; do
  printf '#!/bin/sh\nexec "%s/oss-20261220/oss-cad-suite/bin/%s" "$@"\n' "$PWD" "$t" > fpga-20261220/$t
  chmod +x fpga-20261220/$t
done
export PATH="$PWD/fpga-20261220:$PATH"   # environment より後に打つ
```

- `source oss-cad-suite/environment` は、その端末の `PATH` の前に OSS CAD Suite の `bin` を足す。端末を開き直したら、`source` の行と最後の `export` の行をもう一度打つ
- **2 つの版を混ぜる理由**: 2026-10-14 の nextpnr と gowin_pack で作った回路には、実機だけ誤動作した物がある (11-22)。時間の見積りも、小さな LUT を通る道を数えていなかった (9-3)。
  Apicula の実機試験 (HIL) でも、2026-10-14 の版で作った入力レジスタは値が 0 に張り付いた ([apicula #668](https://github.com/YosysHQ/apicula/issues/668)。2026-12-20 の版では直っている)。
  一方、2026-12-20 の版の Verilator (5.055) では、この本のテストベンチの一部が通らない。シミュレータは CI と同じ 2026-10-14 の版を使う
- 回路を作る 3 つ (Yosys・nextpnr・gowin_pack) は同じ版にそろえる。2026-12-15 の Yosys (0.72+2) は 15-7 の合成が途中で止まった ([yosys #6676](https://github.com/YosysHQ/yosys/issues/6676))。2026-12-20 の版 (0.72+34) では止まらない
- 道具がボードの部品 (掛け算器・メモリ・PLL など) を正しく作るかは、ボードをつないで `sh doTest-hw-tang-nano-20k.sh` で確かめられる (Apicula の HIL を回す。使い方は [tests/fpga-hw/README.md](../../tests/fpga-hw/README.md) の「Apicula の HIL」)
- OS の `apt` で入れた Yosys (Ubuntu 24.04 なら 0.33) があっても、`environment` を読んだ端末では OSS CAD Suite の物が先に見つかる。どちらを使ったかは `yosys -V` で確かめる。
  0.33 は `synth_gowin` に `-family` の指定が無く、20K の合成ができない (0-10)
- 版は日付で固定する。毎日の版で結果の数が少しずつ変わる

入ったかどうかは、版を出して確かめる。手元の結果を並べる (2026-12-21)。

```bash
# WSL2 の bash
yosys -V
nextpnr-himbaechel --version
openFPGALoader --Version
```

```text
Yosys 0.72+34 (git sha1 f91aacab1, Release, Clang /usr/bin/clang++ 21.1.8)
"nextpnr-himbaechel" -- Next Generation Place and Route (Version nextpnr-0.11.1-218-g0989c9d4)
openFPGALoader v1.2.0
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
Tang Nano 20K の FPGA (GW2AR-18) は、一覧の `GW2A(R)-18(C)` の行に当たる (2026-12-21 に openFPGALoader v1.2.0 で出した。v1.1.1 でも同じ)。

## 3. PC から FPGA を見つける

USB-C のケーブルでボードを PC につないだまま、次の 2 つを打つ。
WSL2 では、USB の機器を先に WSL2 へ渡しておく (下の「WSL2 で `lsusb` に何も出ないとき」。初めての PC では、まずここで止まる)。

```bash
# WSL2 の bash
lsusb | grep 0403:6010
openFPGALoader -b tangnano20k --detect
```

- openFPGALoader は 20K の書き込み器を `ft2232` (USB の番号 `0403:6010`) として扱う (`--list-boards` と `--list-cables` の表)。1 行目でその番号が出れば、PC は書き込み器を見ている
- `--detect` は書き込み器を通して FPGA の型番 (IDCODE) を読む。20K の FPGA は `0x0000081b` で、`GW2A(R)-18(C)` の名前が出れば FPGA まで届いている (`--list-fpga` の表)。手元の PC (openFPGALoader v1.1.1) では次の行が出た (2026-12-12)

  ```text
  Jtag frequency : requested 6.00MHz    -> real 6.00MHz
  index 0:
      idcode 0x81b
      manufacturer Gowin
      family GW2A
      model  GW2A(R)-18(C)
      irlength 8
  ```

- 書き込み器だけを並べるなら `openFPGALoader --scan-usb`。ボードをつないでいないと `No USB devices found` と出る (手元の PC で確かめた)
- `lsusb` に出るのに `--detect` が `unable to open ftdi device: -4 (usb_open() failed)` で止まるときは、udev の規則が入っていない (一般のユーザーが書き込み器を開けない)。openFPGALoader のリポジトリの `99-openfpgaloader.rules` を入れ、規則を読み直す。ユーザーが `plugdev` の組に入っていること (`id` で見る)

  ```bash
  # WSL2 の bash
  sudo cp 99-openfpgaloader.rules /etc/udev/rules.d/
  sudo udevadm control --reload-rules && sudo udevadm trigger
  ```

- 見つからないときは、udev の規則と、WSL2 なら usbipd の設定を疑う (下の「WSL2 で `lsusb` に何も出ないとき」)。駄目なら、Sipeed のページにある書き込み器のファームウェアの更新を試す

### WSL2 で `lsusb` に何も出ないとき

<details><summary>usbipd-win でボードを WSL2 に渡す手順 (PowerShell と bash で 4 手)</summary>

WSL2 は Windows の USB の機器を自分からは見ない。Windows の側の usbipd-win で、機器を 1 台ずつ WSL2 に渡す。

1. Windows の PowerShell で次を打ち、`0403:6010` (`USB Serial Converter A, USB Serial Converter B`) の行を探す。行が無ければ、Windows もボードを見ていない。ケーブル (充電専用でないか) と USB の口を替える

   ```powershell
   # Windows の PowerShell
   usbipd list
   ```

2. その行の `BUSID` (例: `2-11`。挿す口で変わる) で共有する。**管理者の PowerShell** で、初回だけ打つ。`STATE` が `Shared` になる

   ```powershell
   # Windows の PowerShell (管理者として実行)
   usbipd bind --busid 2-11
   ```

3. 普通の PowerShell (管理者でなくてよい) で WSL2 につなぐ

   ```powershell
   # Windows の PowerShell
   usbipd attach --wsl --busid 2-11
   ```

4. WSL2 の bash で次を打ち、`Future Technology Devices International, Ltd FT2232C/D/H Dual UART/FIFO IC` の行が出ればよい

   ```bash
   # WSL2 の bash
   lsusb | grep 0403:6010
   ```

- **挿し直すと `attach` は外れる** (`bind` は残る)。書き込むたびに挿し直すなら、Windows の PowerShell で `usbipd attach --wsl --busid 2-11 --auto-attach` を開いたままにする。WSL2 の bash からなら、リポジトリのルートで打つ `sh doUSB-attach-Tang-Nano.sh` が同じことをする (BUSID は `0403:6010` の行から探す。止めるときは Ctrl+C)
- `attach` している間は Windows の側から見えない。Windows 版の Gowin の IDE で書き込むときは、Windows の PowerShell で `usbipd detach --busid 2-11` を打って戻す
- 2026-12-12 に、作者の PC (usbipd-win、Ubuntu 24.04 の WSL2) で 1〜4 を通し、`lsusb` に上の行が出るのを確かめた

</details>

### シリアルのポート (`/dev/ttyUSB*`) を見つける

`attach` すると、Linux の `ftdi_sio` のドライバが書き込み器を FT2232 の 2 口と見て、シリアルのポートを 2 つ作る。
FPGA の UART (8-26) につながるのは **2 つめ (`if01`)** で、1 つめ (`if00`) は書き込み (JTAG) の口になる。

```bash
# WSL2 の bash
ls -l /dev/serial/by-id/
```

手元の PC では次の行が出た (2026-12-12)。`2025030317` はボードごとの番号で、ボードが替われば変わる。

```text
usb-SIPEED_USB_Debugger_2025030317-if00-port0 -> ../../ttyUSB0
usb-SIPEED_USB_Debugger_2025030317-if01-port0 -> ../../ttyUSB1
```

| ポート | by-id の名前の末尾 | 使い道 |
| --- | --- | --- |
| `/dev/ttyUSB0` | `-if00-port0` | 書き込み (JTAG)。openFPGALoader が使う。端末で開かない |
| `/dev/ttyUSB1` | `-if01-port0` | FPGA の UART。端末 (`miniterm` など) で開くのはこちら |

- `ttyUSB` の番号は、ほかの USB シリアルの機器を先につないでいたり、挿し直したりすると変わる。決まった名前で開くなら `/dev/serial/by-id/usb-SIPEED_USB_Debugger_…-if01-port0` を使う
- `/dev/serial/by-id/` が無く `ttyUSB` も出ないときは、`attach` がまだ (上の 3)。`lsusb` に出るのに `ttyUSB` が出ないときは、`dmesg | tail` で `FTDI USB Serial Device converter now attached to ttyUSB…` の行を探す
- ポートの持ち主は `root:plugdev` (読み書きは組まで)。ユーザーが `plugdev` か `dialout` の組に入っていれば (`id` で見る)、`sudo` なしで開ける

### 例: VS Code の Serial Monitor で出荷時の LiteX の端末を開く

手順 1 の LiteX の端末は、VS Code の拡張 [Serial Monitor](https://marketplace.visualstudio.com/items?itemName=ms-vscode.vscode-serial-monitor) (Microsoft) でも開ける。
WSL2 につないだ VS Code に入れると、下のパネルに「Serial Monitor」のタブが出る。そこで次のように選んで「Start Monitoring」を押す。

| 欄 | 選ぶ値 |
| --- | --- |
| Monitor Mode | Serial |
| View Mode | Text |
| Port | `/dev/ttyUSB1 - SIPEED` (`ttyUSB0` は JTAG の口なので選ばない) |
| Baud rate | 115200 |
| Line ending | CRLF |

開いて Enter を押すと `litex>` の札が出る。下の欄に `help` と打って送ると、BIOS のコマンドの一覧が返る。
手元の PC (出荷時のままの 20K) では次のとおりだった (2026-12-12)。

```text
---- Opened the serial port /dev/ttyUSB1 ----
---- Sent utf8 encoded message: "help\r\n" ----
help

LiteX BIOS, available commands:

leds                     - Set Leds value
buttons                  - Get Buttons value
flush_l2_cache           - Flush L2 cache
flush_cpu_dcache         - Flush CPU data cache
crc                      - Compute CRC32 of a part of the address space
ident                    - Identifier of the system
help                     - Print this help

serialboot               - Boot from Serial (SFL)
reboot                   - Reboot
boot                     - Boot from Memory

mem_cmp                  - Compare memory content
mem_speed                - Test memory speed
mem_test                 - Test memory access
mem_copy                 - Copy address space
mem_write                - Write address space
mem_read                 - Read address space
mem_list                 - List available memory regions

sdram_mr_write           - Write SDRAM Mode Register
sdram_test               - Test SDRAM
sdram_init               - Initialize SDRAM (Init + Calibration)

litex>
litex>
```

- 一覧に `leds` と `buttons` があるので、手順 1 の `leds 62` (LED を 1 個だけ点ける) はこの端末から打てる。`buttons` はボタン 2 個の状態を読む
- `sdram_` の 3 つは、20K の FPGA の包みの中にある SDRAM を扱うコマンド
- 一覧が出れば、PC → USB シリアル (`ttyUSB1`) → FPGA の中の LiteX → PC の一巡りが通っている。8-26 のエコーも同じ口を使う
- 字が何も返らないときは、Port が `ttyUSB0` になっていないか、Baud rate が 115200 かを見る。フラッシュを書き換えた品は LiteX が入っていないので何も返らない。どれでもなければ USB を挿し直す (8-26 の[おまけ](26-uart-limit/README.md) の「UART の道だけが止まったとき」)

- 一覧の `serialboot` は、PC で作った C を USB シリアル越しに主記憶へ送って動かすコマンド。仕組み (図) と打ち方は [8-27 LiteX で SoC を組む](27-litex-soc.md) の「`serialboot` の仕組み」。**実物の 20K では、まだ自分の C を載せていない**
- `mem_test` などのメモリのコマンドで、FPGA・包みの中の SDRAM・USB シリアルがそろって動くかを試せる。手元の結果 (SDRAM 8 MiB の `mem_test` が `Memtest OK`) と打ち方は [おまけ: 出荷時の LiteX の端末でボードを試す](03-litex-bios/README.md)

## 4. ブレッドボードに挿す

第 8 章から先の題は、ボードをブレッドボードに挿し、AD3 の Logic で測り、PC から離すときは電池で動かす。その挿し方をここで決めておく。
回路はまだ何も書き込まないので、AD3 との接続だけになる。8-4・8-5・8-7 は、この接続のまま測る。
手順 1〜3 はブレッドボードに挿す前でもできる。

### 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/03-tang-nano-20k-first-test-1.svg)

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
- `5V` (並び 40) と `3V3_19`・`3V3_25` (並び 19・25) は電源のピン。この題では何もつながない

### 部品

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

### 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/03-tang-nano-20k-first-test-1.svg)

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
- 「並び」は図のピンの名前の横に出る番号 (ヘッダの端から数えた順番)。ボードに印字は無く、FPGA のピン番号とも別 (8-2)
- 並び 01〜20 が下の列 (h 行)、並び 21〜40 が上の列 (b 行)。USB-C は並び 01 の側 (左) にある。ボードは 10〜29 列を覆う
- 線は外側の穴から取る。c〜g 行の穴はボードの基板の下になるので使わない
- GND (並び 39) は上の列の 11 列。a11 から上の − レールへ上げ、30 列で上と下の − レールをつなぐ
- 線の色: 黒は GND だけ。緑と黄は AD3 の DIO。赤は電池からボードの `5V` までの + だけ
- ピンヘッダの付いていない品は、先にヘッダを半田付けする。ヘッダが曲がっていると 2 列が同時に入らない

#### 電池で動かす

書き込んだあとのボードは、PC から外して単 3 電池 3 本 (4.5 V) でも動かせる。第 8 章から先の題の実体配線図は、どれもこの配線を描き込んである。
書き込みと PC との UART には USB-C のケーブルが要るので、電池は書き込んだ回路を PC から離して動かすときに使う。

- 電池の + は 1 列 (`a1`) へ入れ、ショットキーダイオード D<sub>1</sub> (1N5819。`b1` がアノード、帯の側のカソードが `b5`) を通して
  上の + レール (`a5` から) へ。+ レールからボードの `5V` (並び 40、10 列) へ赤の線を下ろす。電池の − は上の − レールへ。
  D<sub>1</sub> は USB-C のケーブルの絵を避けて b 行に置いた
- **D<sub>1</sub> は、USB のケーブルと電池を同時につないだとき、USB の 5 V が電池へ流れ込むのを止める** (01-circuits 11-11 で Pico 2 の VSYS に入れたのと同じ考え)。
  電池の 4.5 V は D<sub>1</sub> で 0.3 V ほど下がり、`5V` には約 4.2 V が入る (計算値)。USB をつなぐと USB の 5 V のほうが高いので、ボードは USB から電気を取る
- 上の + レールに来るのは約 4.2 V で、FPGA の IO (3.3 V) より高い。**+ レールから IO のピンへ線を引かない** (0-3)
- **`5V` のピンから入れた電気でボードが動くか、4.2 V でボードの中の電源 (3.3 V ほか) が出るかは確かめていない**。
  動かないときは、ニッケル水素電池 4 本 (4.8 V) に替えるか、USB-C から給電する
- ブレッドボードを流れるのはボードの電流 (100 mA 前後の見込み。測っていない) だけで、ブレッドボードの範囲 (1 穴 200 mA・全体 500 mA) に収まる

#### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ボードの名前 (図3・図4)</summary>

9K (8-2) も同じ形で挿せる。ヘッダの列の間が 9 ピッチ (22.8 mm) なので b 行と i 行に挿し、ボードが 24 列ぶんと長いので full (63 列) のブレッドボードを使う。20K と同じく 10 列から挿して、左の 1〜9 列を電池とダイオードのために空ける。
20K の IO73・IO74 (並び 01・02) の場所には、9K では IO38・IO37 が来る。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/03-tang-nano-20k-first-test-2.svg)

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

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/03-tang-nano-20k-first-test-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図4 Tang Nano 9K で組むとき。AD3 は IO38・IO37 (並び 01・02) へ
board: full
parts:
  U1: tang-nano-9k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky c1 c5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - -t32 -- a32 black
  - -t39 -- -b39 black
  - AD.GND -- -b14 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j11 yellow
```

</details>

- 向かいに挿せる組は a↔h・b↔i・c↔j の 3 つで、b↔i なら外側に 1 穴 (a 行・j 行) が残る。c〜h 行の穴はボードの基板の下になる
- 並び 01〜24 が下の列 (i 行)、並び 25〜48 が上の列 (b 行)。`5V` は並び 31 (27 列)、`GND` は並び 26 (32 列) で、20K と場所が違う
- **右の列の `IO79`〜`IO86` は 1.8 V** なので、この本の測る線には使わない (0-3)。IO38・IO37 は 3.3 V
- 電池の + は `a1` から D<sub>1</sub> (`c1` がアノード、`c5` がカソード) を通して + レールへ、+ レールから `5V` (`a27`) へ。− レールは 39 列で上下をつなぐ
- full のブレッドボードで、レールが中央で切れている品は、上と下の − レールの切れ目を線でまたぐ
- 電池を描いた題のうち 12-4 だけは、右に部品が並んでボードを 10 列へ動かせないので、1 列から挿す。電池は左の端のレールへ直に入れ、ダイオードは `5V` の列に縦に挿す
- ボードの名前は `tangnano9k` (`openFPGALoader -b tangnano9k --detect`。未実行)。FPGA の一覧では `GW1N(R)-9C` の行 (`0x0100481b`) に当たる
- 8-4 から先の題を 9K で組むときは、制約ファイルの `IO_LOC` の番号を 9K の物にする (クロック・ボタン・LED・USB シリアルの番号の違いは 8-2 の表と 8-25)

</details>

## 5. 自己テストを書き込む

LED 6 個を 0.5 秒ごとに 1 個ずつ順に点ける。ボタン S1 を押している間は 6 個とも点き、S2 を押している間は 6 個とも消える。

```verilog
// Tang Nano 20K が届いたときの自己テスト。ボードの LED 6 個を 0.5 秒ごとに 1 個ずつ順に点け、ボタン 2 個で全点灯・全消灯にする
module top #(
    parameter STEP = 13_500_000        // 1 個を点けておくクロック数 (27 MHz で 0.5 s。6 個で 1 周 3 s)
) (
    input        clk,                  // 4 番ピン。ボードの 27 MHz
    input        s1,                   // 88 番ピン。ボタン S1 (押すと 1)。押している間は 6 個とも点く
    input        s2,                   // 87 番ピン。ボタン S2 (押すと 1)。押している間は 6 個とも消える
    output [5:0] led_n                 // 15〜20 番ピン。ボードの LED (0 で点く)
);
    localparam integer W = $clog2(STEP);
    reg [W-1:0] cnt;
    reg [2:0]   pos;                   // 0〜5。今どの LED を点けるか

    initial begin                      // リセットは置かない。書き込んだ直後の値をここで決める
        cnt = {W{1'b0}};
        pos = 3'd0;
    end

    always @(posedge clk)
        if (cnt == STEP[W-1:0] - 1'b1) begin
            cnt <= {W{1'b0}};
            pos <= (pos >= 3'd5) ? 3'd0 : pos + 3'd1;   // 6・7 から始まっても 0 に戻る
        end else
            cnt <= cnt + 1'b1;

    wire [5:0] walk = 6'b000001 << pos;                  // 1 個だけ 1
    wire [5:0] led  = s1 ? 6'b111111 : s2 ? 6'b000000 : walk;

    assign led_n = ~led;
endmodule
```

- ボタンをリセットに使わないので、**ボタンを押さなくても LED が動く**
- 1 個が 0.5 s、1 周が 3.000 s。時計で 10 周を計って 30 s なら、27 MHz の発振器が働いている

制約ファイル `top.cst` (番号は Sipeed の例と同じ。ボタンは 8-25 と同じく `PULL_MODE=DOWN`)。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "s1" 88;
IO_PORT "s1" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "s2" 87;
IO_PORT "s2" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "led_n[0]" 15;
IO_PORT "led_n[0]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[1]" 16;
IO_PORT "led_n[1]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[2]" 17;
IO_PORT "led_n[2]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[3]" 18;
IO_PORT "led_n[3]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[4]" 19;
IO_PORT "led_n[4]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[5]" 20;
IO_PORT "led_n[5]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
```

合成から書き込みまでは、台本 `sim/03-build.sh` 1 本で打てる。上の Verilog と制約は `sim/` に写してある (`03-tang-nano-20k-first-test-top.v`・`03-tang-nano-20k-first-test.cst`)。

```bash
# WSL2 の bash (この題のフォルダ 06-fpga/08-fpga-board で)
sh sim/03-build.sh                    # 合成・配置配線・ビットストリーム・書き込みまで
NOLOAD=1 sh sim/03-build.sh           # ボードが無いときは top.fs を作るところまで
sh sim/03-build.sh top.v top.cst      # 自分で直した top.v と top.cst を使う
```

- 最初に道具の版 (Yosys・nextpnr-himbaechel・gowin_pack の Apicula・openFPGALoader) を出す。結果を書き留めるときは版も書く
- 作った物 (`top.json`・`pnr.json`・`top.fs`) は `/tmp/build-8-3` に置く (`OUT=…` で変えられる)
- 道具が見つからないと止まる。OSS CAD Suite の `bin` を `PATH` に足す (手順 2)

台本は中で次の 4 手を順に打つ。手で打つときもこのとおり。

```bash
# 03-build.sh の中身 (抜粋。top.v と top.cst を置いたフォルダで)
yosys -p "read_verilog top.v; synth_gowin -family gw2a -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

2026-12-12 に、作者の PC (WSL2、OSS CAD Suite 2026-10-14 の Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack (Apicula 0.35.dev3)・openFPGALoader v1.1.1) から最後の行まで通し、`Load SRAM ... 100.00%` の後に `Done` と出た。台本 `sim/03-build.sh` でも同じ日に書き込みまで通った。この打ち方は FPGA の中の SRAM に書く (8-12)。**フラッシュは書き換えないので、電源を入れ直すと出荷時の LiteX に戻る。**
2026-12-20 の版の Yosys (0.72+34)・nextpnr (0.11.1-218)・gowin_pack で打ち直すと、配置配線の結果は LUT4 58 / 20,736・DFF 27・IOB 9、最高の周波数の見積りは 292.48 MHz、`top.fs` は 4,618,824 バイトだった (2026-12-21)。
2026-12-15 の版の nextpnr (0.11.1-179) では、周波数の見積りが 317.76 MHz で、ほかは同じだった。

途中で次の行が出るが、どちらも誤りではない。

- `Info: Cell O_sdram_clk not found` から `IO_sdram_dq[31]` まで 55 行: 20K の FPGA の包みには SDRAM が入っていて、nextpnr はその端子の決まった配置を当てにいく。この回路は SDRAM を使わないので、その名前の部品が無いと知らせるだけ (`Info` の行)
- `gowin_pack` の `UserWarning: Numpy is not available` (`Msgspec`・`fastcrc` も): OSS CAD Suite の中の Python に、速くするための部品が無いという知らせ。`top.fs` の中身は変わらない (4,618,824 バイトで同じ)。
  消すには、2026-12-20 の版 (`oss-20261220/oss-cad-suite`) の中の Python (3.11) に 3 つを入れる。`pip3` は `bin` ではなく `py3bin` にある (`bin` に足した `PATH` では見つからない)。
  OSS CAD Suite を新しい日付の版に入れ替えたら、もう一度入れる

  ```bash
  # WSL2 の bash
  oss-20261220/oss-cad-suite/py3bin/pip3 install numpy msgspec fastcrc   # 手順 2 のフォルダで
  NOLOAD=1 sh sim/03-build.sh 2>&1 | sed -n '/== 3/,$p'    # == 3 の下に UserWarning が出なければ消えた
  ```

### 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/03-tang-nano-20k-first-test-3.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図5 自己テストの LED 6 本を AD3 の Logic で読む。電池でも動かせる
board: full
parts:
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, GND]
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  D1: schottky c1 c5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - AD.DIO0 -- j15 yellow
  - AD.DIO1 -- j16 green
  - AD.DIO2 -- j24 blue
  - AD.DIO3 -- j25 orange
  - AD.DIO4 -- j26 purple
  - AD.DIO5 -- j27 brown
  - AD.GND -- j29 black
expect:
  - match: はボードに載った LED にもつながっています
    why: この題はボードの LED を点ける回路で、AD3 の DIO は入力としてその同じ信号を読むだけなのでぶつからない
```

</details>

- ボードは 10 列から挿す。LED のピンは下の列に `IO15` `IO16` (15・16 列) と `IO17` `IO20` `IO19` `IO18` (24〜27 列。番号の順ではない) で並ぶ
- AD3 の DIO0〜DIO5 を、線が交わらないよう左からこの順につなぎ、GND を `GND` (29 列) へつなぐ。
  **DIO3 が `led_n[5]`、DIO5 が `led_n[3]` と入れ替わる**ので、Logic では線に名前を付けて並べ直す。AD3 の DIO は 3.3 V にする (0-4)。
  **ここで 0 と 1 が読めれば、この 6 本と `GND` のヘッダの半田付けも確かめたことになる**
- 電池の + は 1 列へ入れ、ショットキーダイオード D<sub>1</sub> (1N5819。`c1` がアノード、帯の側が `c5`) を通して上の + レールへ。
  ボードの `5V` (10 列) は + レールへ、`GND` (11 列) は − レールへつなぐ
- 電池と D<sub>1</sub> の考えは手順 4 の「電池で動かす」と同じ。図2 と違うのは、full のブレッドボードを使い、D<sub>1</sub> を c 行に置き、AD3 の線を LED の 6 本へ替えたところ
- 電池が無ければ、電池と D<sub>1</sub> を省いて手順 5 まで進める

### 計器の設定

| 項目 | 設定 |
| --- | --- |
| Logic | DIO0〜DIO5 を Enable。名前は DIO0〜2 が `led_n0`〜`2`、DIO5・4・3 が `led_n3`・`4`・`5`。DIO は 3.3 V。GND を共通にする (0-4) |
| 時間軸 | 500 ms/div (窓 5 s)。トリガの前を 500 ms |
| 標本化 | 1 kS/s (変化は 0.5 s ごと) |
| トリガ | DIO0 の立ち下がり (1 個めの LED が点く瞬間) |

### Logic に見えるはずの画面

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/logic/03-tang-nano-20k-first-test.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図6 0 (点灯) が led_n[0] から led_n[5] へ 0.5 s ごとに移り、3 s で 1 周する
device: ad3
time: 500ms/div
start: -500ms
sample: 1kHz
signals:
  led_n0: dio0 edges -500ms=1 0s=0 500ms=1 3000ms=0 3500ms=1
  led_n1: dio1 edges -500ms=1 500ms=0 1000ms=1 3500ms=0 4000ms=1
  led_n2: dio2 edges -500ms=1 1000ms=0 1500ms=1 4000ms=0
  led_n3: dio5 edges -500ms=1 1500ms=0 2000ms=1
  led_n4: dio4 edges -500ms=1 2000ms=0 2500ms=1
  led_n5: dio3 edges -500ms=0 0s=1 2500ms=0 3000ms=1
cursors: [250ms, 3250ms]
trigger: led_n0 falling at 0s
```

</details>

カーソルは `led_n[0]` の 0 の真ん中に 2 本、1 周あけて置いた。ΔX (Δ はデルタ) が 1 周の 3.000 s になる。
0 にならない線があれば、そのピンのヘッダの半田付けを疑う。

## 6. USB を抜いて電池で動かす

図5 のまま、USB のケーブルを抜く。

- LED が流れ続ければ、ボードは `5V` のピンから入れた電池で動いている (SRAM の中身は、電気が切れない限り残る)
- 電池も外して入れ直すと、SRAM が消えて出荷時の LiteX に戻る (手順 1 と同じ流れ方になる)
- **`5V` のピンから給電できるか、約 4.2 V でボードの中の電源が出るか、USB と電池を同時につないでよいかは確かめていない** (ボードの回路図を読めていない。第 15 章も同じ配線を使うので、ここで最初に確かめる)。
  USB を抜いて止まるなら、ニッケル水素電池 4 本 (4.8 V) に替えるか、USB-C から給電する

ほかの部品 (RGB LED・HDMI・音など) も今すぐ試したいときは、Sipeed の合成済みの例を書き込む ([おまけ: Sipeed のサンプル集を読む](02-tang-nano-examples/README.md))。

## 見るべき値

計算値と資料の値。実機の欄は、作者の PC と 20K で見た物 (2026-12-12)。

| 手順 | 項目 | 見るべき値 | 実機 (見て書く) |
| --- | --- | --- | --- |
| 1 | USB をつないだ直後 | LED が流れる (Sipeed の開封のページ) | |
| 1 | `/dev/ttyUSB1` を 115 200 bps で開いて `help` | `litex>` の札と BIOS のコマンドの一覧 | 出た (2026-12-12) |
| 2 | `yosys -V` など 3 つ | 版が出る | 出た (Yosys 0.72+34・nextpnr-0.11.1-218・openFPGALoader v1.2.0。2026-12-21) |
| 3 | `lsusb` | `0403:6010` の行が出る | 出た (2026-12-12) |
| 3 | `--detect` | `GW2A(R)-18(C)` (IDCODE `0x0000081b`) | `GW2A(R)-18(C)`・`idcode 0x81b` (2026-12-12) |
| 4 | GND の線 | テスタで AD3 の GND と a11 の間が導通 | |
| 5 | LED | 1 個ずつ順に点く。1 個 0.500 s、1 周 3.000 s (10 周で 30 s) | 1 個ずつ順に点いた (目で見た。時間は Logic で測っていない) |
| 5 | S1 を押している間 | 6 個とも点く | 点いた |
| 5 | S2 を押している間 | 6 個とも消える | 消えた |
| 5 | Logic | 図6。`led_n0`〜`led_n5` が順に 0.5 s ずつ 0、ΔX = 3.000 s | |
| 6 | USB を抜く | LED は流れ続ける | |
| 6 | 電池も入れ直す | 出荷時の流れ方に戻る | |

- LED が並びの順に点くかは確かめていない。順が飛んでも、6 個が 1 回ずつ点けばよい
- 6 個とも点いたままなら S1、消えたままなら S2 が 1 に張り付いている (ボタンの向きが逆か故障。向きを「押すと 1」と読んだ根拠は 8-25)。消えたままのときは書き込みの失敗も疑う。押しても変わらなければ、ボタンが GND へ落とす配線の見込み

## シミュレーションでの確かめ

Verilator 5.053 (lint)・Icarus Verilog 14.0 (試験)・Yosys 0.72+34・nextpnr-himbaechel 0.11.1-218・gowin_pack (Apicula 0.37.dev33) で、
手順 5 の `sim/03-tang-nano-20k-first-test-top.v`・`sim/03-tang-nano-20k-first-test.cst`・`sim/03-tang-nano-20k-first-test-tb.v` を通した。配置配線と `gowin_pack` の行は、2026-12-21 に `NOLOAD=1 sh sim/03-build.sh` で走らせ直した数である
(27 MHz で 4.6 s 回し、3.2 s から S1、3.7 s から S2 を 0.2 s ずつ押す試験)。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`) | 警告 0 件 | 0 件 | 合った |
| LED の順 | `led_n[0]` から `[5]` へ 1 個ずつ | 111110 → 111101 → … → 011111 → 111110 | 合った |
| 1 個の時間・1 周 | 0.500 s・3.000 s | 0.500013 s ごと・3.000078 s (試験のクロックの半周期を丸めたぶん) | 合った |
| S1 を押している間 | 6 個とも点く | 3.2〜3.4 s に 000000 | 合った |
| S2 を押している間 | 6 個とも消える | 3.7〜3.9 s に 111111 | 合った |
| 配置配線 | LUT4 58・DFF 27・IOB 9・292.48 MHz | 同じ (周波数は道具の版で変わる) | 合った |
| `gowin_pack` | 4,618,824 バイト | 4,618,824 バイト | 合った |

手順 3 の番号と名前は openFPGALoader v1.1.1 の表で見た。手順 1〜4 の道具の入れ方・ボードの見つけ方・ブレッドボードへの挿し方には Verilog が無いので、シミュレーションの対象外。
確かめていない事: 手順 1 の LED の流れ・手順 4 の配線・手順 5 の Logic での測定・手順 6 (電池)。

## 出典

自作。

- 出荷時の LiteX・電源を入れると LED が流れる・115 200 bps の端末と `leds` のコマンド: Sipeed の [Tang Nano 20K Unbox](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/unbox.html)。
  LiteX の元は [TangNano-20K-example の litex](https://github.com/sipeed/TangNano-20K-example/tree/main/litex) (作り方は `how_to_build.md`)
- LiteX とは: [LiteX の README](https://github.com/enjoy-digital/litex)。20K 向けの定義は litex-boards の
  [`targets/sipeed_tang_nano_20k.py`](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/targets/sipeed_tang_nano_20k.py)、
  `leds` のコマンドは [`bios/cmds/cmd_bios.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/bios/cmds/cmd_bios.c)、
  LED の向きは [`cores/led.py`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/cores/led.py)
- ボードの仕様 (BL616・LED は 0 で点く・ボタン 2 個)・ピン配置・列の間隔: Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html) のピン配置図と寸法図
- Tang Nano 9K のピン配置・列の間隔・1.8 V のピン: Sipeed の [Tang Nano 9K のページ](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html) のピン配置図と寸法図
- ピンの番号: [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の
  [`led/blink_leds/src/blink_leds.cst`](https://github.com/sipeed/TangNano-20K-example/blob/main/led/blink_leds/src/blink_leds.cst) (クロック・LED) と
  [`hdmi/src/hdmi.cst`](https://github.com/sipeed/TangNano-20K-example/blob/main/hdmi/src/hdmi.cst) (ボタン)
- OSS CAD Suite: [YosysHQ/oss-cad-suite-build](https://github.com/YosysHQ/oss-cad-suite-build) の Releases
- 書き込み器の扱い・IDCODE・udev の規則: [openFPGALoader](https://github.com/trabucayre/openFPGALoader) の `--list-boards`・`--list-cables`・`--list-fpga` と `99-openfpgaloader.rules`
- 開いた道具が Tang Nano 9K・20K に対応していること・20K の打ち方: [Apicula](https://github.com/YosysHQ/apicula) の README と `examples/Makefile`
