---
book: fpga
chapter: 8
id: 8-27
title: LiteX で SoC を組む — 模擬で BIOS を起こし、自分の C を serialboot で載せる
tier: 300
source: 自作 (アプリは LiteX の手本 litex_bare_metal_demo の main.c を差し替えた)
board: —
device: SIM
---

# 8-27 LiteX で SoC を組む — 模擬で BIOS を起こし、自分の C を serialboot で載せる

> [!WARNING]
> **この題は実物の 20K では組んでいない。** 手順 1〜4 は、2026-12-13 に作者の PC (WSL2 の Ubuntu 24.04、LiteX 2026.08) で、
> ボードの要らない模擬 (`litex_sim`) の上で通した。自分で作った SoC を実物の 20K に書き込む所 (下の「実物の 20K へ」) は、まだ試していない。

8-3 では、出荷時の Tang Nano 20K に入っている LiteX の SoC (CPU・メモリ・UART を FPGA の中に並べた小さなコンピュータ) の端末を開いた。
この題では LiteX を PC に入れて SoC を自分で作り、ボードの要らない模擬 (`litex_sim`。中身は Verilator) の上で、BIOS を起こすところから
`serialboot` で自分の C を載せるところまでを通す。16-8 (LiteEth) は、この題の SoC にイーサネットを足す。

組まない題なので、実体配線図・Analog Discovery 3・`logic` の図は入れない (PC の中の模擬だけで動く)。

| 段 | すること | 使う物 |
| --- | --- | --- |
| 1 | LiteX を入れる | `litex_setup.py` (LiteX の入れ方の台本) |
| 2 | SoC を作り、模擬で BIOS を起こす | `litex_sim` |
| 3 | 自分の C を作る | `27-litex/` の `build-myapp.sh` と `main.c` |
| 4 | `serialboot` で載せて走らせる | `litex_term` (8-3 で開いた端末と同じ BIOS) |

## 1. LiteX を入れる

```bash
# WSL2 の bash
sudo apt install gcc-riscv64-unknown-elf libevent-dev libjson-c-dev ccache
python3 -m venv ~/litex && . ~/litex/bin/activate
mkdir -p ~/litex-src && cd ~/litex-src
wget https://raw.githubusercontent.com/enjoy-digital/litex/HEAD/litex_setup.py
python3 litex_setup.py --init --install --config=standard --tag=2026.08
pip install meson ninja
```

- LiteX と、CPU (VexRiscv など)・周辺回路 (LiteDRAM・LiteEth など) の部品をまとめて取ってきて、venv に入れる。手元では 85 秒かかった
- `--tag=2026.08` で LiteX の Release の版に固定する。付けないと、その日の開発中の版が入る
- RISC-V の C のコンパイラは Ubuntu の包み (`gcc-riscv64-unknown-elf`、手元では 13.2.0) で足りた。LiteX の README にある `litex_setup.py --gcc=riscv` は使っていない
- `libevent-dev` と `libjson-c-dev` は `litex_sim` の模擬の部品が使う。`ccache` は 2 回めからのビルドを速くする
- 端末を開き直したら、`. ~/litex/bin/activate` をもう一度打つ

## 2. SoC を作り、模擬で BIOS を起こす

```bash
# WSL2 の bash (端末 1。作業用のフォルダで)
mkdir -p ~/litex-work && cd ~/litex-work
litex_sim --cpu-type=vexriscv --integrated-main-ram-size=0x100000 --uart-tcp
```

- `litex_sim` は、SoC の Verilog を作り、BIOS を作り、Verilator で模擬の実行ファイルを作って走らせる。
  手元では、走らせてから待ち受けまで 10 秒だった (`ccache` が効いた状態。初めてのビルドの時間は測っていない)
- `--integrated-main-ram-size=0x100000` は、主記憶 1 MiB を FPGA の中のメモリで作る指定。付けないと主記憶が無く、自分の C を置く所が無い
- `--uart-tcp` は、SoC の UART を PC の TCP の 1234 番に出す指定。模擬は、端末がつながるまで待つ
- 作った物は `build/sim/` に入る。番地の表 `csr.csv` と、C から使うヘッダ (`software/include/generated/csr.h` など) もここにある

付けずに走らせると (`litex_sim --cpu-type=vexriscv` だけ)、その端末に BIOS がそのまま出る。手元で出た SoC の中身は次のとおり。

```text
--================ SoC =================--
CPU:  VexRiscv @ 1MHz
BUS:  wishbone 32-bit data/32-bit addr
CSR:  32-bit data big ordering
ROM:  128.0KiB
SRAM: 8.0KiB
```

- `@ 1MHz` は模擬の中の時計の値。PC の上では、実際には 1 秒に数百万クロックの見当で進んだ
- この端末は 8-3 の出荷時の LiteX と同じ BIOS で、`help`・`mem_list`・`mem_test` が同じように使える

## 3. 自分の C を作る

```bash
# WSL2 の bash (端末 2。~/litex-work で)
. ~/litex/bin/activate
cd ~/litex-work
sh <教科書のフォルダ>/06-fpga/08-fpga-board/27-litex/build-myapp.sh
```

- `build-myapp.sh` (この題のフォルダ `27-litex/`) は、LiteX に付いている手本のアプリ (`litex_bare_metal_demo`) を `myapp/` に写し、
  `main.c` だけを `27-litex/` の物に差し替えて `make` する。手元では `myapp/myapp.bin` (3808 バイト) ができた
- 起動の決まり (`crt0`) と置き場の決まり (`linker.ld`) は手本のまま。コードは主記憶 (`main_ram`、`0x40000000` から)、変数とスタックは SRAM に置く
- `main.c` は「Hello を出す → 1〜10000 の素数を数える → その間のクロック数を timer0 で測る」。
  `timer0_load_write()` などの関数は、手順 2 で LiteX が作ったヘッダ `csr.h` にある。番地を手で書かなくてよい

## 4. `serialboot` で載せて走らせる

```bash
# WSL2 の bash (端末 2 のまま)
litex_term --kernel myapp/myapp.bin --kernel-adr 0x40000000 socket://localhost:1234
```

端末が開いたら Enter を押して `litex>` を出し、`serialboot` と打つ。手元では次のように出た。

```text
litex> serialboot
[LITEX-TERM] Uploading myapp/myapp.bin to 0x40000000 (3808 bytes)...
[LITEX-TERM] Upload failed with length 251, window 8: device reported a serial frame error.
[LITEX-TERM] Upload failed with length 251, window 4: device reported a serial frame error.
[LITEX-TERM] Upload failed with length 251, window 1: device reported a serial frame error.
[LITEX-TERM] Upload complete (21.0KB/s).
[LITEX-TERM] Booting the device.
--============== Liftoff! ==============--
Hello from my C on LiteX (sys_clk 1000000 Hz)
primes <= 10000: 1229
cycles: 5364767
done.
```

(転送の途中の行は一部を省いた)

- `socket://localhost:1234` は、実物の 20K の `/dev/ttyUSB1` (8-3 の手順 3) の代わり。模擬の UART は TCP なので、ポートの名前の所に TCP の行き先を書く。ほかは実物と同じ打ち方
- **`device reported a serial frame error` が出ても待てばよい。** `litex_term` が自分で区切りを 251 バイトから小さくして送り直し、送り終える。進み具合の表示は 55〜58% のまま `Upload complete` になったが、動きは正しかった
- 10000 以下の素数は 1229 個で、答えは合っている。数えるのに 536 万 4767 クロックかかった。
  実物の 20K の SoC (litex-boards の既定で 48 MHz) なら約 0.11 秒にあたる (計算だけ。実物では測っていない)
- 止めるときは、端末 1 で Ctrl+C、端末 2 の `litex_term` は Ctrl+C を 2 回

## `serialboot` の仕組み — 実物の 20K と PC の間で何が起きるか

BIOS の `serialboot` は、PC で作ったプログラムを USB シリアル越しに主記憶へ送り、そこへ飛んで動かすコマンド。PC と 20K は USB-C のケーブル 1 本でつながり、その中に書き込み (JTAG) と UART の 2 本の道が通っている (図1)。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/plantuml/27-litex-soc-1.svg)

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
- ケーブルの先の BL616 が USB を JTAG と UART の 2 本に分ける ([8-3](03-tang-nano-20k-first-test.md) の手順 3 の表)。`serialboot` が使うのは UART の道だけで、JTAG の道は SoC そのものを書き込むとき (openFPGALoader) に使う
- FPGA の中では、BIOS が UART から受けた字を `MAIN_RAM` に並べ、送り終わるとそこへ飛ぶ

流れは次の 4 段。

1. **PC でクロスコンパイルする。** PC の `gcc` (x86 向け) ではなく、FPGA の中の CPU (RISC-V) 向けの `riscv64-unknown-elf-gcc` を使う。番地は SoC の番地の表に合わせ、主記憶 `MAIN_RAM` (`0x40000000`。出荷時の 20K の番地は[8-3 のおまけ: 出荷時の LiteX の端末でボードを試す](03-litex-bios/README.md)の `mem_list`) に置く形でリンクする。LiteX が SoC を作るときに出す C のヘッダ (`csr.h`・`mem.h`) と小さな C の文庫 (`libbase`) を使う。最後に `objcopy -O binary` で、ELF から中身だけのバイナリ (`.bin`) にする
2. **FPGA に SoC を入れておく。** `serialboot` が送るのはプログラムだけ。CPU と UART の回路 (出荷時の LiteX か、自分で作った LiteX の SoC) は先に FPGA に入っている必要がある
3. **送る。** 受け取るのは FPGA の中の BIOS で、PC の側は LiteX に付いている端末 `litex_term`。BIOS は起動のたびと `serialboot` と打ったときに合図の文字列を UART に出し、`litex_term` が答えると、SFL (Serial Flash Loader) という CRC 付きの区切りで受け取る

   ```bash
   # WSL2 の bash
   litex_term /dev/ttyUSB1 --kernel=app.bin --kernel-adr=0x40000000
   # 端末が開いたら、litex> に serialboot と打つ (電源を入れ直しても始まる)
   ```

4. **動かす。** 送り終わると BIOS が `0x40000000` へ飛び、`Executing booted program at 0x40000000` の後に自分のプログラムの出力が出る

3 と 4 の UART の上のやり取りを、時間の順に並べると図2 になる。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/plantuml/27-litex-soc-2.svg)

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
- 115 200 bps では 1 秒に約 10 KB しか送れず、1 MB に約 100 秒かかる。大きなプログラムを送るなら、SoC の UART を **921 600 bps** にして作り直し、`litex_term` も同じ速さで開く。この値は実物を測って決めた ([8-26 のおまけ: USB シリアルは何 bps まで通るか](26-uart-limit/README.md)。Windows から送るなら 230 400 bps)

  ```bash
  # WSL2 の bash
  # SoC を 921 600 bps の UART で作り直して書き込む (出荷時の LiteX は 115 200 bps のまま)
  python3 -m litex_boards.targets.sipeed_tang_nano_20k --uart-baudrate=921600 --build --load
  litex_term /dev/ttyUSB1 --speed=921600 --kernel=app.bin --kernel-adr=0x40000000
  ```

  - 1 行目の作り直しは litex-boards の 20K の定義を使う。合成の道具の既定は Gowin EDA (`--toolchain=apicula` で開いた道具にもできるが、20K で SoC 全体が動いた記録はまだ見当たらない)。**この 2 行は実物では打っていない**
  - LiteX の UART は 1 ビットの長さをシステムクロックで数えて作る。48 MHz なら 921 600 bps でも 1 ビットに約 52 クロックある
- 転送の初めに `device reported a serial frame error` と出ることがある。`litex_term` が自分で区切りを縮めて送り直すので、待てばよい (上の手順 4 の模擬で確かめた)
- **実物の 20K では、まだ自分の C を載せていない。** 上の流れは LiteX のソースと模擬で確かめた分 (模擬の打ち方は上の手順 1〜4)

## 実物の 20K へ (未検証)

手順 2 の SoC の代わりに litex-boards の 20K の定義で SoC を作れば、手順 3・4 の C はそのまま実物で動くはず。
打ち方は上の「`serialboot` の仕組み」の 3 にある。

```bash
# WSL2 の bash (未検証。合成の道具の既定は Gowin EDA)
python3 -m litex_boards.targets.sipeed_tang_nano_20k --build --load
litex_term /dev/ttyUSB1 --kernel=myapp/myapp.bin --kernel-adr=0x40000000
```

- 実物の SoC で作り直すと `csr.h` の中身 (番地) も変わるので、`build-myapp.sh` に実物のビルドのフォルダ (`build/sipeed_tang_nano_20k`) を渡して C を作り直す
- 合成の道具の既定は Gowin EDA。`--toolchain=apicula` で、この冊の開いた道具 (Yosys・nextpnr-himbaechel・`gowin_pack`) にもできる。
  ただし 20K で SoC 全体が開いた道具で動いた記録はまだ見当たらず、「UART が出なかった」という報告がある ([litex-boards#618](https://github.com/litex-hub/litex-boards/issues/618))
- `--load` は SRAM に書くので、USB を挿し直すと出荷時の LiteX に戻る。`--flash` はフラッシュに書くので、出荷時の回路が消える
  (出荷時の `.fs` は [Sipeed の例のリポジトリ](https://github.com/sipeed/TangNano-20K-example/tree/main/litex) にあり、書き戻せる)

## この先

LiteX の部品は、この冊で手で書いた回路と同じ物が多い。比べると、手で書いた回路の答え合わせになる。どれもまだ試していない。

| LiteX の部品 | この冊で手で書いた物 |
| --- | --- |
| LiteDRAM (SDRAM のコントローラ) | 15-3 20K の SDRAM |
| LiteSDCard・`--with-spi-sdcard` | 15-7 TF カードを SPI モードで読む |
| LiteEth (Ethernet) | 第 16 章 10BASE-T |
| VexRiscv (CPU) | 11-17 PicoRV32 を実物の FPGA に載せる |
| 周辺回路の番地 (`csr.csv`) | 13 章の mmRISC-2 のモデル (LiteX と同じ番地) |

- FPGA の中のロジックアナライザ LiteScope も模擬で試したが、PC と SoC をつなぐ道 (UARTBone) が模擬の中で字を落とし、
  取り込んだ値が当てにならなかった (10 回の読み出しのうち、壊れずに読めたのは 3 回)。実物の USB シリアルでは試していない

## 道具と置き場

台本は `27-litex/` に置いた。

| ファイル | 中身 |
| --- | --- |
| `main.c` | 自分の C (素数を数え、timer0 でクロック数を測る) |
| `build-myapp.sh` | 手本のアプリを写して `main.c` を差し替え、`make` する。引数は SoC のビルドのフォルダ (既定 `build/sim`) |

- 確かめた版: LiteX 2026.08 (`litex_setup.py --tag=2026.08`)、Verilator 5.042、`gcc-riscv64-unknown-elf` 13.2.0、meson 1.12.1、Ubuntu 24.04 (WSL2)
- LiteX の入れ物 (`~/litex`・`~/litex-src`) と作業用のフォルダ (`~/litex-work`) は、教科書のフォルダの外に置く

## 見るべき値

| 手順 | 項目 | 見るべき値 | 模擬 (`litex_sim`、2026-12-13) |
| --- | --- | --- | --- |
| 2 | BIOS の SoC の表 | `CPU: VexRiscv @ 1MHz`・`ROM: 128.0KiB`・`SRAM: 8.0KiB` | 同じ |
| 3 | `myapp/myapp.bin` | できる | 3,808 バイト |
| 4 | `serialboot` | `Upload complete` の後に `Liftoff!` と自分の C の出力 | 出た (途中で `serial frame error` を 3 回送り直した) |
| 4 | 10000 以下の素数 | 1229 個 | 1229 |
| 4 | 数えるのにかかったクロック | — | 5,364,767 (48 MHz なら約 0.11 s。計算だけ) |

## シミュレーションでの確かめ

LiteX 2026.08・Verilator 5.042・`gcc-riscv64-unknown-elf` 13.2.0 で、手順 1〜4 を 2026-12-13 に通した (上の表の「模擬」の欄)。
模擬の中のクロックは 1 MHz で、PC の上の実際の速さとは別。10000 以下の素数が 1229 個なのは、数えた答えとして合っている。
確かめていない事: 実物の 20K での SoC の合成と書き込み・921 600 bps での転送・LiteScope (模擬では字を落とした)。

## 出典

自作。

- LiteX: [LiteX の README](https://github.com/enjoy-digital/litex) (入れ方と `litex_sim`)・[Release 2026.08](https://github.com/enjoy-digital/litex/releases/tag/2026.08)
- 手本のアプリ: LiteX の [`soc/software/demo`](https://github.com/enjoy-digital/litex/tree/master/litex/soc/software/demo)
- `serialboot` の流れ (合図の文字列・SFL・飛ぶ番地): LiteX の [`bios/boot.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/bios/boot.c) と [`tools/litex_term.py`](https://github.com/enjoy-digital/litex/blob/master/litex/tools/litex_term.py)。C の手本は [`software/demo/main.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/demo/main.c)
- 20K の定義: litex-boards の [`targets/sipeed_tang_nano_20k.py`](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/targets/sipeed_tang_nano_20k.py)
