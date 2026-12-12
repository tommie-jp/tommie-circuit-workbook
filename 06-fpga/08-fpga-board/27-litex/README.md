# おまけ: LiteX で SoC を自分で組む — 模擬で BIOS を起こし、自分の C を serialboot で載せる

[8-27 Tang Nano 20K が届いたら](../27-tang-nano-20k-first-test.md) のおまけ。題ではないので、目次と進み具合の表には出ない。

8-27 では、出荷時に入っている LiteX の SoC を使った。ここでは LiteX を PC に入れて SoC を自分で作り、
ボードの要らない模擬 (`litex_sim`。中身は Verilator) の上で、BIOS を起こすところから
8-27 の `serialboot` で自分の C を載せるところまでを通す。
2026-12-13 に作者の PC (WSL2 の Ubuntu 24.04、LiteX 2026.08) で確かめた。

**自分で作った SoC を実物の 20K に書き込む所 (下の「実物の 20K へ」) は、まだ試していない。**

| 段 | すること | 使う物 |
| --- | --- | --- |
| 1 | LiteX を入れる | `litex_setup.py` (LiteX の入れ方の台本) |
| 2 | SoC を作り、模擬で BIOS を起こす | `litex_sim` |
| 3 | 自分の C を作る | `build-myapp.sh` (このフォルダ) と `main.c` |
| 4 | `serialboot` で載せて走らせる | `litex_term` (8-27 と同じ端末) |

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
- この端末は 8-27 の出荷時の LiteX と同じ BIOS で、`help`・`mem_list`・`mem_test` が同じように使える

## 3. 自分の C を作る

```bash
# WSL2 の bash (端末 2。~/litex-work で)
. ~/litex/bin/activate
cd ~/litex-work
sh <教科書のフォルダ>/06-fpga/08-fpga-board/27-litex/build-myapp.sh
```

- `build-myapp.sh` は、LiteX に付いている手本のアプリ (`litex_bare_metal_demo`) を `myapp/` に写し、
  `main.c` だけをこのフォルダの物に差し替えて `make` する。手元では `myapp/myapp.bin` (3808 バイト) ができた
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

- `socket://localhost:1234` は、8-27 の `/dev/ttyUSB1` の代わり。模擬の UART は TCP なので、ポートの名前の所に TCP の行き先を書く。ほかは 8-27 と同じ打ち方
- **`device reported a serial frame error` が出ても待てばよい。** `litex_term` が自分で区切りを 251 バイトから小さくして送り直し、送り終える。進み具合の表示は 55〜58% のまま `Upload complete` になったが、動きは正しかった
- 10000 以下の素数は 1229 個で、答えは合っている。数えるのに 536 万 4767 クロックかかった。
  実物の 20K の SoC (litex-boards の既定で 48 MHz) なら約 0.11 秒にあたる (計算だけ。実物では測っていない)
- 止めるときは、端末 1 で Ctrl+C、端末 2 の `litex_term` は Ctrl+C を 2 回

## 実物の 20K へ (未検証)

手順 2 の SoC の代わりに litex-boards の 20K の定義で SoC を作れば、手順 3・4 の C はそのまま実物で動くはず。
打ち方は 8-27 の「`serialboot` とは」の節にある。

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

| ファイル | 中身 |
| --- | --- |
| `main.c` | 自分の C (素数を数え、timer0 でクロック数を測る) |
| `build-myapp.sh` | 手本のアプリを写して `main.c` を差し替え、`make` する。引数は SoC のビルドのフォルダ (既定 `build/sim`) |

- 確かめた版: LiteX 2026.08 (`litex_setup.py --tag=2026.08`)、Verilator 5.042、`gcc-riscv64-unknown-elf` 13.2.0、meson 1.12.1、Ubuntu 24.04 (WSL2)
- LiteX の入れ物 (`~/litex`・`~/litex-src`) と作業用のフォルダ (`~/litex-work`) は、教科書のフォルダの外に置く

## 出典

自作。

- LiteX: [LiteX の README](https://github.com/enjoy-digital/litex) (入れ方と `litex_sim`)・[Release 2026.08](https://github.com/enjoy-digital/litex/releases/tag/2026.08)
- 手本のアプリ: LiteX の [`soc/software/demo`](https://github.com/enjoy-digital/litex/tree/master/litex/soc/software/demo)
- 20K の定義: litex-boards の [`targets/sipeed_tang_nano_20k.py`](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/targets/sipeed_tang_nano_20k.py)
