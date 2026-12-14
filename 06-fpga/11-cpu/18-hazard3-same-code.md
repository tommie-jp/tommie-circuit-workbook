---
book: fpga
chapter: 11
id: 11-18
title: Pico 2 の中の RISC-V (Hazard3) で同じ機械語を走らせる
tier: 300
source: 自作 (走らせる機械語は 11-16 の blink。RP2350 の RISC-V のコアは Luke Wren の Hazard3)
board: BB
device: PICO
---

# 11-18 Pico 2 の中の RISC-V (Hazard3) で同じ機械語を走らせる

> [!WARNING]
> **この題は実機で組んでいない。** Pico 2 のプログラムは RISC-V と ARM の両方で `.uf2` までビルドし、RP2350 のエミュレータ (picoemu) の RISC-V の側で、
> 機械語の実行を命令の記録で確かめた。書き込んで動かしてはいない。出力ピンの周期と「1 秒に何命令」は**測っていない** (表の空欄は測って書く)。図の時間の目盛は仮の値である。

11-16 では、Pico 2 の CPU が RISC-V の CPU (PicoRV32) の**回路を計算して**、RISC-V の機械語を走らせた。
ところが Pico 2 のチップ (RP2350) には、初めから RISC-V の CPU が入っている。Arm の Cortex-M33 が 2 つと、RISC-V の **Hazard3** が 2 つあり、どちらを使うかをビルドで選ぶ。
Hazard3 は RV32I を含む命令セット (RV32IMAC と拡張) を実行するので、11-16 の `blink` の機械語は**そのまま動く**。

この題では、`blink` の 6 語 (24 バイト) を Pico SDK のプログラムの中に配列として置き、Hazard3 に実行させる。出力ピンの周期を 11-16・11-17 と同じ測り方で読み、
3 つを並べる。Soft-FPGA の上の RISC-V、実物の FPGA の上の RISC-V、シリコンの RISC-V である。

回路は 5-5 と同じブレッドボードを使う。図は [5-5 の図1・図2](../05-soft-fpga-pico/05-clock-measure.md) を見る
(前の題と同じ基板にプログラムだけを足す題なので、回路図と実体配線図を再掲しない)。使うのは GP17 (AD3 の DIO1) と GP4 の LED だけである。

## 決めたこと

| 項目 | 決め | 理由 |
| --- | --- | --- |
| 走らせる機械語 | 11-16 の `blink` の 6 語。1 ビットも替えない | `blink` は番地を引数でもらい、飛び先は PC からの差。どこに置いても、どの CPU の出力ピンでも動く (11-16) |
| 置き場 | 初期値つきの配列 (RAM)。関数へのポインタに直して呼ぶ | RAM に置いた語を命令として実行する。フラッシュから読む待ちが入らない |
| 出力ピンの番地 (a0) | SIO の `gpio_togl` (`&sio_hw->gpio_togl`) | 「1 を書いたビットのピンが反転する」レジスタ。11-13 の枠の 0xFFFF_FFF4 と同じ決まりなので、同じ `sw` で反転する |
| 反転するビット (a1) | GP17 と GP4 (`(1 << 17) \| (1 << 4)`) | AD3 と LED に同時に出す。引数なので機械語は替わらない |
| 回数 (a2) | 1000 | 11-16・11-17 と同じ。反転 1 回が 3004 命令 |
| ビルド | `PICO_PLATFORM=rp2350-riscv` | これで Hazard3 が動く。既定 (Arm) のビルドでは機械語を呼ばず、同じ形のループを C で回す |
| 電源 | USB の 5 V から Pico 2 が 3.3 V を作る。GPIO は 3.3 V (0-3) | 5-5 と同じ |

## Pico 2 のプログラム

`hazard118.c`:

```c
// 11-18 Pico 2 の中の RISC-V (Hazard3) で、11-16 の blink の機械語をそのまま走らせる
// RISC-V でビルドしたとき (PICO_PLATFORM=rp2350-riscv) だけ機械語を呼ぶ。ARM でビルドすると、同じ形のループを C で回す
#include "pico/stdlib.h"

#define PIN_AUX 17                      // AD3 の DIO1 へ (5-5 の基板の AUX)
#define PIN_LED 4                       // LED (5-5 の基板の GP4)
#define MASK    ((1u << PIN_AUX) | (1u << PIN_LED))
#define N       1000u                   // 内側のループの回数。11-16 と同じ

#ifdef __riscv
#include "hardware/structs/sio.h"
// 11-16 の blink の機械語 6 語 (RV32I)。const を付けないので RAM に置かれる
static uint32_t blink_code[6] = {
    0x00060793,     // addi a5,a2,0
    0x00079663,     // bne  a5,zero,+12
    0x00b52023,     // sw   a1,0(a0)
    0xff5ff06f,     // jal  zero,-12
    0xfff78793,     // addi a5,a5,-1
    0xff1ff06f,     // jal  zero,-16
};
typedef void (*blink_fn)(volatile uint32_t *reg, uint32_t mask, uint32_t n);
#endif

int main(void) {
    gpio_init_mask(MASK);
    gpio_set_dir_out_masked(MASK);
#ifdef __riscv
    // a0 = 「1 を書いたビットが反転する」レジスタの番地、a1 = 反転するビット、a2 = n。戻ってこない
    ((blink_fn)(uintptr_t)blink_code)(&sio_hw->gpio_togl, MASK, N);
#else
    bool on = false;
    while (true) {
        for (uint32_t i = N; i != 0; i--) {
            tight_loop_contents();
            __asm__ volatile ("");     // 空のループを消させない
        }
        on = !on;
        gpio_put_masked(MASK, on ? MASK : 0u);
    }
#endif
}
```

- `blink_code` の 6 語は、11-16 の逆アセンブルの 0x14〜0x28 番地と同じ語である。確かめの手順で、`sim/16-blink.hex` の 6 語めからと突き合わせる
- 関数を呼ぶと、引数は a0・a1・a2 に入る (RISC-V の呼び出しの決まり)。`blink` が受け取る形と同じなので、配列の番地を関数として呼ぶだけでよい
- `blink` は戻らない。Pico SDK の初期化 (クロックを 150 MHz にするなど) は `main` の前に済んでいる
- Arm でビルドした `.uf2` に RISC-V の機械語を呼ばせると、Cortex-M33 が知らない命令として止まる。`#ifdef __riscv` で分けた
- MicroPython 版は書かない。機械語の配列を実行する所を PC のスタブで確かめられないため

`CMakeLists.txt`:

```cmake
cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD pico2 CACHE STRING "Board type")
include(pico_sdk_import.cmake)
project(hazard118 C CXX ASM)
set(CMAKE_C_STANDARD 11)
pico_sdk_init()

add_executable(hazard118 hazard118.c)
target_compile_options(hazard118 PRIVATE -Wall -Wextra)
target_link_libraries(hazard118 pico_stdlib)
pico_add_extra_outputs(hazard118)
```

RISC-V でビルドするには、RISC-V 用の GCC が要る。11-13 の xPack の GCC (`riscv-none-elf-gcc`) を `wb-pico-sdk` のコンテナに見せて、名前の頭を教える。

```bash
# WSL2 の bash
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD":/work -v <GCC を展開した所>:/gcc:ro -w /work wb-pico-sdk \
  bash -c 'cp /opt/pico-sdk/external/pico_sdk_import.cmake . && \
  cmake -S . -B build-riscv -DPICO_BOARD=pico2 -DPICO_PLATFORM=rp2350-riscv \
        -DPICO_TOOLCHAIN_PATH=/gcc -DPICO_GCC_TRIPLE=riscv-none-elf && cmake --build build-riscv -j8'
```

- `-DPICO_PLATFORM=rp2350-riscv` を外すと Arm のビルドになる (`build-arm` に分けて作った)
- Pico SDK が探す GCC の名前は `riscv32-unknown-elf` と `riscv32-corev-elf`。xPack の物は `riscv-none-elf` なので、`PICO_GCC_TRIPLE` で教える
- Pico SDK は `-march=rv32imac_zicsr_zifencei_zba_zbb_zbs_zbkb` でコンパイルする。`main` は圧縮命令 (16 ビット) 混じりになるが、配列の 6 語は RV32I の 32 ビットの命令のままである

`build-riscv/hazard118.uf2` (13 312 バイト、text 6 240 バイト) と `build-arm/hazard118.uf2` (12 800 バイト、text 9 992 バイト) ができた。**実機では動かしていない。**
書き込みは 0-2 と同じ (BOOTSEL を押しながら USB をつなぎ、出たドライブにコピー)。RISC-V の `.uf2` も同じ手順で書ける。

逆アセンブルすると、`main` は引数を 3 つ用意して RAM の配列へ飛んでいる。

```text
1000010a:  d00007b7  lui   a5,0xd0000
10000110:  02878513  addi  a0,a5,40      # d0000028 = gpio_togl
10000116:  3e800613  li    a2,1000
1000011a:  10000097  auipc ra,0x10000
1000011e:  01a080e7  jalr  26(ra)        # 20000134 <blink_code>
```

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO1 (GP17) を Enable。DIO は 3.3 V で、Pico 2 の GPIO とそろう (0-4) |
| 時間軸 | 20 µs/div (µ はマイクロ) から始め、2〜5 周期が入るように合わせる。標本化 10 MHz |
| トリガ | DIO1 の立ち上がり |
| カーソル | 続く 2 つの立ち上がりに置く。ΔX (Δ はデルタ) が 1 周期 = 6008 命令 |

## Logic に見えるはずの画面

**時間の目盛は仮** (反転 1 回を 30 µs と置いて描いた。実測ではない)。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/logic/18-hazard3-same-code.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図1 GP17 の 1 周期が 6008 命令 (反転 1 回を仮に 30 µs として描いた。実測ではない)
device: ad3
time: 20us/div
start: -20us
sample: 10MHz
signals:
  GP17: dio1 edges -20us=0 0us=1 30us=0 60us=1 90us=0 120us=1 150us=0
cursors: [0us, 60us]
trigger: GP17 rising at 0s
```

</details>

- **1 秒の命令の数 = 6008 ÷ ΔX (秒)**。11-16 の図1・11-17 の図1 と同じ読み方で、時間軸だけが違う
- 図の仮の値 (ΔX = 60 µs) なら 1 億命令/s になる。これは仮の目盛での計算で、測った値ではない
- LED (GP4) は同じ波形で、速すぎて点滅は見えない。半分の明るさで点いて見えるはず (見込み)

## 見るべき値

命令の数はシミュレーションと picoemu で数えた値。Hazard3 と Soft-FPGA の時間は**測っていない** (空欄は測って書く)。FPGA の列は 27 MHz からの計算値。

| 項目 | Soft-FPGA の PicoRV32 (11-16) | FPGA の PicoRV32 (11-17) | Pico 2 の Hazard3 (この題) |
| --- | --- | --- | --- |
| 機械語 | `blink` の 6 語 | 同じ | 同じ |
| 反転 1 回の命令 | 3004 個 | 3004 個 | 3004 個 (picoemu の命令の記録) |
| 反転 1 回のクロック | 15 019 クロック | 15 019 クロック | (測って書く)。150 MHz のサイクルの数 |
| 出力ピンの周期 | (測って書く)。見積りは 0.23〜0.46 s | 1.1125 ms (計算値) | (測って書く)。見積りは 40〜80 µs |
| 1 秒の命令の数 | (測って書く)。見積りは 1.3 万〜2.6 万 | 540 万 (計算値) | (測って書く)。見積りは 0.75 億〜1.5 億 |
| CPU を作っている物 | Cortex-M33 が回路を計算する | LUT 2 111 個とフリップフロップ 819 個 (Tang Nano 20K) | チップの中の専用の回路 |

Hazard3 の見積りは、150 MHz で 1 命令を 1〜2 サイクルと**仮定**した値である (確かめていない)。3004 命令は 3004〜6008 サイクル = 20〜40 µs で、周期はその 2 倍になる。
見積りが合っていれば、同じ 24 バイトの機械語が、Soft-FPGA の数千倍、FPGA の 14〜28 倍の速さで回る。
FPGA の PicoRV32 が Hazard3 より遅いのは、クロックが 27 MHz と低いことと、1 命令に 4〜7 クロックを使う作りのためである (11-13)。

同じ Pico 2 の上で、11-16 は RISC-V を「計算して」動かし、この題は RISC-V を「そのまま」動かした。差の大きさが、回路を計算で真似ることの値段である。

## プログラムでの確かめ

本文の `hazard118.c` を、RISC-V と Arm の両方でビルドして確かめた。**実機では動かしていない。**

| 見た物 | 結果 | 道具 |
| --- | --- | --- |
| 配列の 6 語が 11-16 の `blink` と同じか | `sim/16-blink.hex` の 6〜11 語めと一致 | `sim/18-hazard3-run.sh` |
| RISC-V のビルド | `.uf2` 13 312 バイト。`main` が `gpio_togl` の番地 (0xD000_0028)・1000 を用意して RAM の 0x2000_0134 へ飛ぶ | `wb-pico-sdk` (Pico SDK 2.2.0) + xPack GCC 15.2.0、`objdump` |
| Hazard3 での実行 | 1830 命令めから RAM の `blink` に入り、その後の 56 085 命令は全部 6 語の中。`sw` (反転) は 18 回で、間隔は全部 3004 命令 | picoemu の `-arch rv32 -debug` の命令の記録 (`sim/18-hazard3-picoemu.py`) |
| Arm のビルド (機械語を呼ばない側) | `.uf2` 12 800 バイト。GP17 と GP4 が同じ時刻に反転する | picoemu (Cortex-M33)・`tests/pico/host/cases/11-18-hazard3-same-code.c` (層 A。ループ 1000 回ごとに反転) |

`sim/18-hazard3-run.sh` (1 行め) と `sim/18-hazard3-picoemu.py` (2 行めから) の出力:

```text
PASS blink_code の 6 語は 16-blink.hex の 6〜11 語めと同じ
PASS 1830 命令めから、RAM の 0x20000134 番地の blink を実行している
PASS その後の 56085 命令は全部 blink の 6 語の中で、機械語は 11-16 の物と同じ
PASS sw (反転) は 18 回。間隔は [3004] 命令 (期待 3004)
ALL PASS
```

picoemu は 5-2 と同じ版 (Docker の `wb-picoemu`)。RISC-V の側では、`gpio_togl` への書き込みが GPIO の記録 (`-gpio-trace`) に出なかった。
そのため**ピンの変化は確かめていない**。確かめたのは、Hazard3 のモデルが 6 語を命令として実行し、3004 命令ごとに `sw` に来ることまでである。

見ていない物: 実機の Hazard3 での実行、GP17 の波形と周期、RAM の配列を実行できること (実機の保護の設定)、1 命令のサイクルの数

## 出典

- 自作。走らせる機械語は 11-16。RISC-V のビルドの指定 (`PICO_PLATFORM=rp2350-riscv`・`PICO_GCC_TRIPLE`・`-march`) は Pico SDK 2.2.0 の
  `cmake/preload/toolchains/pico_riscv_gcc.cmake` を読んだ。[Pico SDK](https://github.com/raspberrypi/pico-sdk)
- RP2350 に Cortex-M33 と Hazard3 が 2 つずつ入っていること、SIO の `GPIO_OUT_XOR` (SDK の名前は `gpio_togl`):
  [RP2350 のデータシート](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf)
- Hazard3: [Wren6991/Hazard3](https://github.com/Wren6991/Hazard3) (Luke Wren、Apache-2.0)
- エミュレータは [picoemu](https://github.com/danish9661/pico-emulator) (danish9661、MIT)。コンパイラは [xPack GNU RISC-V Embedded GCC](https://github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack)
