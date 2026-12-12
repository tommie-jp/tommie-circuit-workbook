---
book: fpga
chapter: 8
id: 8-27
title: Tang Nano 20K が届いたら — 出荷時の動き・書き込み器・LED 6 個とボタン 2 個を順に確かめる
tier: 100
source: 自作
board: BB
device: FPGA
reviewed: 2026-12-12
---

# 8-27 Tang Nano 20K が届いたら — 出荷時の動き・書き込み器・LED 6 個とボタン 2 個を順に確かめる

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator の lint を通し、PC のシミュレーションで LED の順とボタンを確かめ、
> 合成・配置配線・ビットストリーム作りまで手元の PC で通した。USB の接続と FPGA の検出 (手順 2)、SRAM への書き込みと LED・ボタンの動き (手順 3) は実機で通した (2026-12-12)。Logic での測定と電池での動作 (手順 4) は確かめていない。
> 「見るべき値」は計算値と資料の値で、測った値ではない。

Tang Nano 20K を買ったら、自分の回路を載せる前に**ボードが壊れていないか**を確かめる。
後で動かない原因を「自分の Verilog」と「ボード」に分けるためである。確かめは軽い順に 4 つ。

1. **USB をつなぐだけ** — 出荷時に入っている回路で LED が流れるか
2. **PC から見つける** — 書き込み器 (BL616) の先に FPGA が見えるか
3. **自己テストを書き込む** — 発振器・LED 6 個・ボタン 2 個と、LED につながるヘッダの 6 本を見る
4. **USB を抜く** — ヘッダの `5V` に入れた電池でボードが動くか

道具の入れ方は 8-3、合成から書き込みまでの 4 手の意味は 8-4、20K 向けの打ち方は 8-25 にある。
HDMI・SDRAM・RGB LED・TF カード・スピーカーはこの題で見ない (第 15 章の各題が確かめになる)。
オシロの図は入れない (見るのは 0 か 1 かと順序なので、Logic の図にする)。回路図も入れない (足す部品は電池と D<sub>1</sub> だけで、図3 で足りる)。

コマンドは Windows 11 の WSL2 (Ubuntu) で打つ。コマンドの枠の 1 行目に、打つ所を `# WSL2 の bash` か `# Windows の PowerShell` と書いた。Linux の PC なら、bash の枠だけを打ち、PowerShell の枠は飛ばす。

## 1. USB をつないで出荷時の動きを見る

USB-C のケーブルで PC につなぐ。ピンヘッダの付いていない品は、ブレッドボードに挿す前でもこの確かめはできる。

- Sipeed の開封のページによると、出荷時の回路は LiteX (FPGA の中に作った小さなコンピュータ。下の「LiteX とは」) で、**電源を入れると LED が流れる**
- 同じページによると、PC にシリアルポートが現れ、115 200 bps で開くと LiteX の端末が出る。`leds 62` と打つと LED が 1 個だけ点く。端末が出るところまでは手元でも確かめた (下の「例: VS Code の Serial Monitor で…」)
- LED が流れなければ、ケーブル (充電専用でないか) と USB の口を替える。フラッシュを書き換えた品は流れないので、手順 2 へ進む

### LiteX とは

[LiteX](https://github.com/enjoy-digital/litex) は、FPGA の中に CPU・メモリ・UART・タイマーなどを並べた小さなコンピュータ (SoC) を組み立てる、オープンソースの道具 (BSD-2-Clause)。

- ボード (ピン・クロック) と SoC の中身を Python で書くと、LiteX が Verilog と制約ファイルを作り、合成の道具を呼び、CPU で動かす BIOS まで作る
- 20K の出荷時の回路は、LiteX に付いている 20K 向けの定義から作る (Sipeed の作り方では、RISC-V のコンパイラを入れてコマンド 1 行)。この定義に、LED 6 個を順に流す回路 (`LedChaser`) が入っている。手順 1 で LED が流れるのはこの回路
- 端末は BIOS の物。`leds` は LED のレジスタに値を書くコマンドで、62 は 2 進の 111110。LED は 0 で点くので 1 個だけ点く (LiteX のソースからの読みで、実機では見ていない)
- 13-2 の Linux を起こすモデルも、同じ LiteX の UART とタイマーを使う
- LiteX を PC に入れて SoC を自分で作り、ボードの要らない模擬 (`litex_sim`) で自分の C を載せるところまでは、[おまけ: LiteX で SoC を自分で組む](27-litex/README.md) で通した

## 2. PC から FPGA を見つける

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

- `lsusb` に出るのに `--detect` が `unable to open ftdi device: -4 (usb_open() failed)` で止まるときは、udev の規則が入っていない (一般のユーザーが書き込み器を開けない)。openFPGALoader のリポジトリの `99-openfpgaloader.rules` を入れ、規則を読み直す。ユーザーが `plugdev` の組に入っていること (`id` で見る)

  ```bash
  # WSL2 の bash
  sudo cp 99-openfpgaloader.rules /etc/udev/rules.d/
  sudo udevadm control --reload-rules && sudo udevadm trigger
  ```

- 見つからないときは、udev の規則と、WSL2 なら usbipd の設定を疑う (8-3)。駄目なら、Sipeed のページにある書き込み器のファームウェアの更新を試す

### WSL2 で `lsusb` に何も出ないとき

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

- **挿し直すと `attach` は外れる** (`bind` は残る)。書き込むたびに挿し直すなら、Windows の PowerShell で `usbipd attach --wsl --busid 2-11 --auto-attach` を開いたままにする。WSL2 の bash からなら `sh sim/27-usb-attach.sh` が同じことをする (BUSID は `0403:6010` の行から探す。止めるときは Ctrl+C)
- `attach` している間は Windows の側から見えない。Windows 版の Gowin の IDE で書き込むときは、Windows の PowerShell で `usbipd detach --busid 2-11` を打って戻す
- 2026-12-12 に、作者の PC (usbipd-win、Ubuntu 24.04 の WSL2) で 1〜4 を通し、`lsusb` に上の行が出るのを確かめた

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
- 字が何も返らないときは、Port が `ttyUSB0` になっていないか、Baud rate が 115200 かを見る。フラッシュを書き換えた品は LiteX が入っていないので何も返らない。どれでもなければ USB を挿し直す ([おまけ](27-uart-limit/README.md) の「UART の道だけが止まったとき」)

### `serialboot` とは — 自分の C を USB シリアルで載せて動かす

一覧の `serialboot` は、PC で作ったプログラムを USB シリアル越しに主記憶へ送り、そこへ飛んで動かすコマンド。PC と 20K は USB-C のケーブル 1 本でつながり、その中に書き込み (JTAG) と UART の 2 本の道が通っている (図1)。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/plantuml/27-tang-nano-20k-first-test-1.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 PC と Tang Nano 20K は USB-C の 1 本でつながり、中に JTAG と UART の 2 本の道がある

rectangle "PC (WSL2)" as PC {
  rectangle "main.c" as SRC
  rectangle "riscv64-unknown-elf-gcc\n+ objcopy" as GCC #FFF8E1
  rectangle "app.bin" as BIN
  rectangle "litex_term\n(/dev/ttyUSB1)" as TERM #E6F4EA
  rectangle "openFPGALoader\n(/dev/ttyUSB0 の口)" as OFL #E3F2FD
}

rectangle "USB-C の\nケーブル" as CABLE

rectangle "Tang Nano 20K" as BOARD {
  rectangle "BL616\n(PC からは FT2232 の\n2 口に見える)" as BL #EEEEEE
  rectangle "FPGA GW2AR-18 (LiteX の SoC)" as FPGA {
    rectangle "UART" as UART #E6F4EA
    rectangle "RISC-V の CPU\n+ BIOS (ROM)" as CPU
    rectangle "MAIN_RAM\nSDRAM 8 MiB\n0x40000000" as RAM #FFF8E1
  }
}

SRC --> GCC
GCC --> BIN
BIN --> TERM
TERM --> CABLE : 2 口め (if01)\n115 200 bps
OFL --> CABLE : 1 口め (if00)\nビットストリーム
CABLE --> BL
BL --> UART : UART
BL --> FPGA : JTAG
UART --> CPU
CPU --> RAM : app.bin を置き、\nそこへ飛ぶ
@enduml
```

</details>

- 図の左は PC の中の流れ。C をクロスコンパイルして `app.bin` を作り、`litex_term` が USB シリアルの 2 口め (`/dev/ttyUSB1`) へ流す
- ケーブルの先の BL616 が USB を JTAG と UART の 2 本に分ける (手順 2 の表)。`serialboot` が使うのは UART の道だけで、JTAG の道は SoC そのものを書き込むとき (openFPGALoader) に使う
- FPGA の中では、BIOS が UART から受けた字を `MAIN_RAM` に並べ、送り終わるとそこへ飛ぶ

流れは次の 4 段。

1. **PC でクロスコンパイルする。** PC の `gcc` (x86 向け) ではなく、FPGA の中の CPU (RISC-V) 向けの `riscv64-unknown-elf-gcc` を使う。番地は SoC の番地の表に合わせ、主記憶 `MAIN_RAM` (`0x40000000`、下の `mem_list`) に置く形でリンクする。LiteX が SoC を作るときに出す C のヘッダ (`csr.h`・`mem.h`) と小さな C の文庫 (`libbase`) を使う。最後に `objcopy -O binary` で、ELF から中身だけのバイナリ (`.bin`) にする
2. **FPGA に SoC を入れておく。** `serialboot` が送るのはプログラムだけ。CPU と UART の回路 (出荷時の LiteX か、自分で作った LiteX の SoC) は先に FPGA に入っている必要がある
3. **送る。** 受け取るのは FPGA の中の BIOS で、PC の側は LiteX に付いている端末 `litex_term`。BIOS は起動のたびと `serialboot` と打ったときに合図の文字列を UART に出し、`litex_term` が答えると、SFL (Serial Flash Loader) という CRC 付きの区切りで受け取る

   ```bash
   # WSL2 の bash
   litex_term /dev/ttyUSB1 --kernel=app.bin --kernel-adr=0x40000000
   # 端末が開いたら、litex> に serialboot と打つ (電源を入れ直しても始まる)
   ```

4. **動かす。** 送り終わると BIOS が `0x40000000` へ飛び、`Executing booted program at 0x40000000` の後に自分のプログラムの出力が出る

3 と 4 の UART の上のやり取りを、時間の順に並べると図2 になる。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/plantuml/27-tang-nano-20k-first-test-2.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title 図2 serialboot のやり取り — 合図・区切りごとの送受・飛ぶ

participant "人" as USER
participant "litex_term\n(PC)" as TERM
participant "BIOS\n(FPGA の中の CPU)" as BIOS
participant "MAIN_RAM\n(SDRAM)" as RAM

USER -> TERM : serialboot と打つ\n(か、電源を入れ直す)
TERM -> BIOS : litex> serialboot
BIOS -> TERM : 合図 sL5DdSMmkekro
TERM -> BIOS : 答え z6IHG7cYDID6o
loop app.bin を送り終えるまで
  TERM -> BIOS : 区切り 1 つ\n(番地・データ・CRC)
  BIOS -> RAM : CRC が合えば書く
  BIOS -> TERM : 受けた (合わなければ送り直しを頼む)
end
TERM -> BIOS : 「0x40000000 から動かせ」の区切り
BIOS -> RAM : 0x40000000 へ飛ぶ
RAM -> TERM : app.bin が動き、\n出力を同じ UART に出す
@enduml
```

</details>

- 合図と答えの文字列は LiteX のソースに書かれた決まった並び。`litex_term` は、端末に流れてくる字の中からこの合図を見つけると、自分で答えて送り始める
- 区切りごとに CRC で確かめ、合わなければ送り直す。`device reported a serial frame error` (下) は、この送り直しの知らせ
- 送り終えた後の出力も同じ UART に出るので、`litex_term` の画面でそのまま読める

- 「LiteX が載せる」というより、**FPGA の中の BIOS と PC の `litex_term` の組**が載せる
- 主記憶は FPGA の包みの中の SDRAM。電源を切ると消えるので、フラッシュの出荷時の LiteX は残る
- 115 200 bps では 1 秒に約 10 KB しか送れず、1 MB に約 100 秒かかる。大きなプログラムを送るなら、SoC の UART を **921 600 bps** にして作り直し、`litex_term` も同じ速さで開く。この値は実物を測って決めた ([おまけ: USB シリアルは何 bps まで通るか](27-uart-limit/README.md)。Windows から送るなら 230 400 bps)

  ```bash
  # WSL2 の bash
  # SoC を 921 600 bps の UART で作り直して書き込む (出荷時の LiteX は 115 200 bps のまま)
  python3 -m litex_boards.targets.sipeed_tang_nano_20k --uart-baudrate=921600 --build --load
  litex_term /dev/ttyUSB1 --speed=921600 --kernel=app.bin --kernel-adr=0x40000000
  ```

  - 1 行目の作り直しは litex-boards の 20K の定義を使う。合成の道具の既定は Gowin EDA (`--toolchain=apicula` で開いた道具にもできるが、20K で SoC 全体が動いた記録はまだ見当たらない)。**この 2 行は実物では打っていない**
  - LiteX の UART は 1 ビットの長さをシステムクロックで数えて作る。48 MHz なら 921 600 bps でも 1 ビットに約 52 クロックある
- 転送の初めに `device reported a serial frame error` と出ることがある。`litex_term` が自分で区切りを縮めて送り直すので、待てばよい (LiteX の模擬 `litex_sim` で確かめた)
- **実物の 20K では、まだ自分の C を載せていない。** 上の流れは LiteX のソースと模擬で確かめた分 (模擬の打ち方は [おまけ: LiteX で SoC を自分で組む](27-litex/README.md))

### LiteX の端末でボードを試す — `mem_list`・`mem_test`・`mem_speed`

出荷時の LiteX の BIOS は、メモリを書いて読み返す試験と、速さを測るコマンドを持っている。
自分の回路を書き込む前に、FPGA・その包みの中の SDRAM・USB シリアルがそろって動くことをここで確かめておける。
下の出力はどれも、出荷時のままの 20K で打った物 (2026-12-12)。

#### 1. 何が載っているかを見る

```text
litex> ident
Ident: LiteX SoC on Tang Nano 20K 2023-03-13 17:09:34
litex> mem_list
Available memory regions:
ROM       0x00000000 0x20000
SRAM      0x10000000 0x2000
MAIN_RAM  0x40000000 0x800000
CSR       0xf0000000 0x10000
```

| 領域 | 番地 | 大きさ | 中身 |
| --- | --- | --- | --- |
| ROM | `0x00000000` | 128 KiB | BIOS のプログラム |
| SRAM | `0x10000000` | 8 KiB | FPGA の中のブロック RAM。BIOS が変数とスタックに使う |
| MAIN_RAM | `0x40000000` | 8 MiB | 包みの中の SDRAM (64 Mbit) |
| CSR | `0xf0000000` | 64 KiB | LED・UART・タイマーなどのレジスタ |

- `ident` の日付は、この LiteX の回路を作った日。ボードの出荷の時期で違うかもしれない
- **試験は MAIN_RAM (`0x40000000`) で行う。** SRAM を `mem_test` で書くと、BIOS の変数とスタックを壊して端末が止まる (LiteX のソースの注)。止まったら USB を挿し直す

#### 2. 書いて読み返す — `mem_test` と `sdram_test`

使い方は、引数を付けずに打つと出る。

```text
litex> mem_test
mem_test <addr> [<maxsize>]
```

`<addr>` から `<maxsize>` バイトに疑似乱数の列を書き、読み返して比べる。大きさは省かずに書く (省いたときの大きさは LiteX の版で違う)。

```text
litex> mem_test 0x40000000 0x100000
Memtest at 0x40000000 (1.0MiB)...
  Write: 0x40000000-0x40100000 1.0MiB
   Read: 0x40000000-0x40100000 1.0MiB
Memtest OK
```

- `Write:` と `Read:` の行は、進むにつれて同じ行に書き直される (128 KiB ごと)。上は終わったときの字
- 最後が `Memtest OK` ならよい。データ線・番地線・中身のどれかが合わないと、`memtest_data error @ …` のような行と誤りの数 (`bus errors`・`addr errors`・`data errors`) が出て、最後が `Memtest KO` になる
- `sdram_test` は MAIN_RAM の頭から、大きさの 1/32 (8 MiB なら 256 KiB) を同じように試す近道

```text
litex> sdram_test
Memtest at 0x40000000 (256.0KiB)...
  Write: 0x40000000-0x40040000 256.0KiB
   Read: 0x40000000-0x40040000 256.0KiB
Memtest OK
```

- **出荷時の BIOS の `sdram_test` は大きさを受け付けない。** 今の LiteX は `sdram_test [size]` で大きさを選べるが、`sdram_test 0x800000` と打っても `Memtest at 0x40000000 (256.0KiB)...` と出て、256 KiB しか試さなかった (エラーも出ない)
- SDRAM の 8 MiB を全部試すときは `mem_test` に大きさを書く。手元では 9 秒ほどで終わった (BIOS の札が戻るまで)

```text
litex> mem_test 0x40000000 0x800000
Memtest at 0x40000000 (8.0MiB)...
  Write: 0x40000000-0x40800000 8.0MiB
   Read: 0x40000000-0x40800000 8.0MiB
Memtest OK
```

#### 3. 速さを測る — `mem_speed`

```text
litex> mem_speed
mem_speed <addr> <size> [<readonly>] [<random>]
```

`<readonly>` を `1` にすると読むだけ、`<random>` を `1` にすると順番でなくばらばらの番地を読み書きする。

| 打ったコマンド | 何を測るか | 書く | 読む |
| --- | --- | --- | --- |
| `mem_speed 0x40000000 0x100000` | SDRAM を 1 MiB、順番に | 12.9 MiB/s | 16.1 MiB/s |
| `mem_speed 0x40000000 0x100000 1` | 同じ所を読むだけ | — | 16.1 MiB/s |
| `mem_speed 0x40000000 0x100000 0 1` | 同じ所をばらばらの番地で | 12.9 MiB/s | 67.3 KiB/s |
| `mem_speed 0x10000000 0x1000 1` | SRAM を 4 KiB、読むだけ | — | 20.8 MiB/s |

```text
litex> mem_speed 0x40000000 0x100000
Memspeed at 0x40000000 (Sequential, 1.0MiB)...
  Write speed: 12.9MiB/s
   Read speed: 16.1MiB/s
```

- 速さは BIOS の CPU (1 語ずつ読み書きする小さな RISC-V) が回す繰り返しの速さで、SDRAM そのものの限界ではない。自分の回路で SDRAM を使うときの目安にはならない
- ばらばらの番地で読むと 1/250 ほどに落ちる。順番に読むときと違って、読むたびに別の所を開き直す手間がかかるためと見られる (中身までは確かめていない)
- SRAM は読むだけなら試してよい (`1` を付けて読むだけにする)

#### 4. 1 語ずつ書いて読む — `mem_write`・`mem_read`・`mem_cmp`

```text
litex> mem_write 0x40000000 0x12345678 4
litex> mem_read 0x40000000 32
Memory dump:
0x40000000  78 56 34 12 78 56 34 12 78 56 34 12 78 56 34 12  xV4.xV4.xV4.xV4.
0x40000010  ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff  ................
litex> mem_cmp 0x40000000 0x40000004 3
mem_cmp finished, same content.
```

- `mem_write <番地> <値> [個数] [大きさ]` は、32 ビットの値を個数だけ並べて書く。`mem_read <番地> [バイト数]` は 16 バイトずつ並べて見せる
- `78 56 34 12` と逆に並ぶのは、RISC-V が小さい桁を先の番地に置く (リトルエンディアン) から
- `mem_cmp <番地1> <番地2> <語数>` は 2 か所を比べる。同じ値を 4 語書いたので、1 語ずらして比べても同じになる
- `buttons` は何も押さずに `Buttons value: 0x3` だった。押したときの値は見ていない

## 3. 自己テストを書き込む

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

合成から書き込みまでは、台本 `sim/27-build.sh` 1 本で打てる。上の Verilog と制約は `sim/` に写してある (`27-tang-nano-20k-first-test-top.v`・`27-tang-nano-20k-first-test.cst`)。

```bash
# WSL2 の bash (この題のフォルダ 06-fpga/08-fpga-board で)
sh sim/27-build.sh                    # 合成・配置配線・ビットストリーム・書き込みまで
NOLOAD=1 sh sim/27-build.sh           # ボードが無いときは top.fs を作るところまで
sh sim/27-build.sh top.v top.cst      # 自分で直した top.v と top.cst を使う
```

- 最初に道具の版 (Yosys・nextpnr-himbaechel・gowin_pack の Apicula・openFPGALoader) を出す。結果を書き留めるときは版も書く
- 作った物 (`top.json`・`pnr.json`・`top.fs`) は `/tmp/build-8-27` に置く (`OUT=…` で変えられる)
- 道具が見つからないと止まる。OSS CAD Suite の `bin` を `PATH` に足す (0-10)

台本は中で次の 4 手を順に打つ。手で打つときもこのとおり。

```bash
# 27-build.sh の中身 (抜粋。top.v と top.cst を置いたフォルダで)
yosys -p "read_verilog top.v; synth_gowin -family gw2a -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

2026-12-12 に、作者の PC (WSL2、OSS CAD Suite 2026-10-14 の Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack (Apicula 0.35.dev3)・openFPGALoader v1.1.1) から最後の行まで通し、`Load SRAM ... 100.00%` の後に `Done` と出た。台本 `sim/27-build.sh` でも同じ日に書き込みまで通った。この打ち方は FPGA の中の SRAM に書く (8-12)。**フラッシュは書き換えないので、電源を入れ直すと出荷時の LiteX に戻る。**
配置配線の結果は LUT4 58 / 20,736・DFF 27・IOB 9、最高の周波数の見積りは 292.57 MHz、`top.fs` は 4,618,782 バイトだった。

途中で次の行が出るが、どちらも誤りではない。

- `Info: Cell O_sdram_clk not found` から `IO_sdram_dq[31]` まで 55 行: 20K の FPGA の包みには SDRAM が入っていて、nextpnr はその端子の決まった配置を当てにいく。この回路は SDRAM を使わないので、その名前の部品が無いと知らせるだけ (`Info` の行)
- `gowin_pack` の `UserWarning: Numpy is not available` (`Msgspec`・`fastcrc` も): OSS CAD Suite の中の Python に、速くするための部品が無いという知らせ。`top.fs` の中身は変わらない (4,618,782 バイトで同じ)。
  消すには、OSS CAD Suite の中の Python (3.11) に 3 つを入れる。`pip3` は `bin` ではなく `py3bin` にある (`bin` に足した `PATH` では見つからない)。
  OSS CAD Suite を新しい日付の版に入れ替えたら、もう一度入れる

  ```bash
  # WSL2 の bash
  ~/tools/oss-cad-suite/py3bin/pip3 install numpy msgspec fastcrc
  NOLOAD=1 sh sim/27-build.sh 2>&1 | sed -n '/== 3/,$p'    # == 3 の下に UserWarning が出なければ消えた
  ```

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/27-tang-nano-20k-first-test.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図3 Tang Nano 20K に電池と AD3 の Logic をつなぐ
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
```

</details>

- ボードは 10 列から挿す。LED のピンは下の列に `IO15` `IO16` (15・16 列) と `IO17` `IO20` `IO19` `IO18` (24〜27 列。番号の順ではない) で並ぶ
- AD3 の DIO0〜DIO5 を、線が交わらないよう左からこの順につなぎ、GND を `GND` (29 列) へつなぐ。
  **DIO3 が `led_n[5]`、DIO5 が `led_n[3]` と入れ替わる**ので、Logic では線に名前を付けて並べ直す。AD3 の DIO は 3.3 V にする (0-4)。
  **ここで 0 と 1 が読めれば、この 6 本と `GND` のヘッダの半田付けも確かめたことになる**
- 電池の + は 1 列へ入れ、ショットキーダイオード D<sub>1</sub> (1N5819。`c1` がアノード、帯の側が `c5`) を通して上の + レールへ。
  ボードの `5V` (10 列) は + レールへ、`GND` (11 列) は − レールへつなぐ
- D<sub>1</sub> は、USB と電池を同時につないだとき、USB の 5 V が電池へ流れ込むのを止める (01-circuits 11-11 と同じ考え)。
  `5V` に入るのは約 4.2 V (電池の 4.5 V − 約 0.3 V。計算値)
- 電池が無ければ、電池と D<sub>1</sub> を省いて手順 3 まで進める

## 計器の設定

| 項目 | 設定 |
| --- | --- |
| Logic | DIO0〜DIO5 を Enable。名前は DIO0〜2 が `led_n0`〜`2`、DIO5・4・3 が `led_n3`・`4`・`5`。DIO は 3.3 V。GND を共通にする (0-4) |
| 時間軸 | 500 ms/div (窓 5 s)。トリガの前を 500 ms |
| 標本化 | 1 kS/s (変化は 0.5 s ごと) |
| トリガ | DIO0 の立ち下がり (1 個めの LED が点く瞬間) |

## Logic に見えるはずの画面

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/logic/27-tang-nano-20k-first-test.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図4 0 (点灯) が led_n[0] から led_n[5] へ 0.5 s ごとに移り、3 s で 1 周する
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

## 4. USB を抜いて電池で動かす

図3 のまま、USB のケーブルを抜く。

- LED が流れ続ければ、ボードは `5V` のピンから入れた電池で動いている (SRAM の中身は、電気が切れない限り残る)
- 電池も外して入れ直すと、SRAM が消えて出荷時の LiteX に戻る (手順 1 と同じ流れ方になる)
- **`5V` のピンから給電できるか、約 4.2 V でボードの中の電源が出るか、USB と電池を同時につないでよいかは確かめていない** (ボードの回路図を読めていない。第 15 章も同じ配線を使うので、ここで最初に確かめる)。
  USB を抜いて止まるなら、ニッケル水素電池 4 本 (4.8 V) に替えるか、USB-C から給電する

## 見るべき値

計算値と資料の値。実機で見たのは手順 2 と手順 3 の目で見る 3 行 (2026-12-12)。

| 手順 | 項目 | 見るべき値 | 実機 (見て書く) |
| --- | --- | --- | --- |
| 1 | USB をつないだ直後 | LED が流れる (Sipeed の開封のページ) | |
| 2 | `lsusb` | `0403:6010` の行が出る | 出た (2026-12-12) |
| 2 | `--detect` | `GW2A(R)-18(C)` (IDCODE `0x0000081b`) | `GW2A(R)-18(C)`・`idcode 0x81b` (2026-12-12) |
| 3 | LED | 1 個ずつ順に点く。1 個 0.500 s、1 周 3.000 s (10 周で 30 s) | 1 個ずつ順に点いた (目で見た。時間は Logic で測っていない) |
| 3 | S1 を押している間 | 6 個とも点く | 点いた |
| 3 | S2 を押している間 | 6 個とも消える | 消えた |
| 3 | Logic | 図4。`led_n0`〜`led_n5` が順に 0.5 s ずつ 0、ΔX = 3.000 s | |
| 4 | USB を抜く | LED は流れ続ける | |
| 4 | 電池も入れ直す | 出荷時の流れ方に戻る | |

- LED が並びの順に点くかは確かめていない。順が飛んでも、6 個が 1 回ずつ点けばよい
- 6 個とも点いたままなら S1、消えたままなら S2 が 1 に張り付いている (ボタンの向きが逆か故障。向きを「押すと 1」と読んだ根拠は 8-25)。消えたままのときは書き込みの失敗も疑う。押しても変わらなければ、ボタンが GND へ落とす配線の見込み

## シミュレーションでの確かめ

Verilator 5.053 (lint)・Icarus Verilog 14.0 (試験)・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack (Apicula 0.35.dev3) で、
`sim/27-tang-nano-20k-first-test-top.v`・`sim/27-tang-nano-20k-first-test.cst`・`sim/27-tang-nano-20k-first-test-tb.v` を通した。配置配線と `gowin_pack` の行は、2026-12-12 に `NOLOAD=1 sh sim/27-build.sh` で走らせ直して同じ数だった
(27 MHz で 4.6 s 回し、3.2 s から S1、3.7 s から S2 を 0.2 s ずつ押す試験)。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`) | 警告 0 件 | 0 件 | 合った |
| LED の順 | `led_n[0]` から `[5]` へ 1 個ずつ | 111110 → 111101 → … → 011111 → 111110 | 合った |
| 1 個の時間・1 周 | 0.500 s・3.000 s | 0.500013 s ごと・3.000078 s (試験のクロックの半周期を丸めたぶん) | 合った |
| S1 を押している間 | 6 個とも点く | 3.2〜3.4 s に 000000 | 合った |
| S2 を押している間 | 6 個とも消える | 3.7〜3.9 s に 111111 | 合った |
| 配置配線 | LUT4 58・DFF 27・IOB 9・292.57 MHz | 同じ (周波数は道具の版で変わる) | 合った |
| `gowin_pack` | 4,618,782 バイト | 4,618,782 バイト | 合った |

手順 2 の番号と名前は openFPGALoader v1.1.1 の表で見た。手順 2 (`lsusb` と `--detect`) と手順 3 (書き込み・LED・S1・S2) は 2026-12-12 に実機で通した。確かめていない事: 手順 1 (出荷時の動き)・手順 3 の Logic での測定・手順 4 (電池)。

## 出典

自作。

- 出荷時の LiteX・電源を入れると LED が流れる・115 200 bps の端末と `leds` のコマンド: Sipeed の [Tang Nano 20K Unbox](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/unbox.html)。
  LiteX の元は [TangNano-20K-example の litex](https://github.com/sipeed/TangNano-20K-example/tree/main/litex) (作り方は `how_to_build.md`)
- LiteX とは: [LiteX の README](https://github.com/enjoy-digital/litex)。20K 向けの定義は litex-boards の
  [`targets/sipeed_tang_nano_20k.py`](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/targets/sipeed_tang_nano_20k.py)、
  `leds` のコマンドは [`bios/cmds/cmd_bios.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/bios/cmds/cmd_bios.c)、
  LED の向きは [`cores/led.py`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/cores/led.py)
- `serialboot` の流れ (合図の文字列・SFL・飛ぶ番地): LiteX の [`bios/boot.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/bios/boot.c) と [`tools/litex_term.py`](https://github.com/enjoy-digital/litex/blob/master/litex/tools/litex_term.py)。C の手本は [`software/demo/main.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/demo/main.c)
- `mem_test`・`mem_speed`・`mem_write`・`mem_read`・`mem_cmp` と `sdram_test` の使い方と出力: LiteX の [`bios/cmds/cmd_mem.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/bios/cmds/cmd_mem.c)・[`bios/cmds/cmd_litedram.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/bios/cmds/cmd_litedram.c)・[`libbase/memtest.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/libbase/memtest.c)。出力は出荷時の 20K (2023-03-13 版の BIOS) で打って取った
- ボードの仕様 (BL616・LED は 0 で点く・ボタン 2 個): Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- ピンの番号: [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の
  [`led/blink_leds/src/blink_leds.cst`](https://github.com/sipeed/TangNano-20K-example/blob/main/led/blink_leds/src/blink_leds.cst) (クロック・LED) と
  [`hdmi/src/hdmi.cst`](https://github.com/sipeed/TangNano-20K-example/blob/main/hdmi/src/hdmi.cst) (ボタン)
- 書き込み器の扱いと IDCODE: [openFPGALoader](https://github.com/trabucayre/openFPGALoader) の `--list-boards`・`--list-cables`・`--list-fpga`
- 20K の打ち方: [Apicula](https://github.com/YosysHQ/apicula) の `examples/Makefile`
