---
book: fpga
chapter: 11
id: 11-16
title: PicoRV32 を Pico 2 の Soft-FPGA で動かす — 1 秒に何命令か測る
tier: 300
source: 自作 (CPU は YosysHQ の PicoRV32、ISC ライセンス。picorv32.v はこのリポジトリに置かない。ビルドの部品は 5-1 と同じく tommie-jp/Soft-FPGA-Reversi の物。枠と uart_tx は 11-13・7-1)
board: BB
device: PICO
---

# 11-16 PicoRV32 を Pico 2 の Soft-FPGA で動かす — 1 秒に何命令か測る

> [!WARNING]
> **この題は実機で組んでいない。** Pico 2 のプログラムは `.uf2` までビルドし、RP2350 のエミュレータ (picoemu) でピンの変わり方をクロックの数で確かめた。
> 書き込んで動かしてはいない。1 クロックの時間と「1 秒に何命令」は**測っていない** (表の空欄は測って書く)。図の時間の目盛は仮の値である。

11-13 では、PicoRV32 を PC の Verilator で回した。この題では、同じ枠と同じ PicoRV32 を **Pico 2 の Soft-FPGA** (第 5 章) で回す。
Pico 2 の CPU (Cortex-M33) が、RISC-V の CPU の回路を 1 クロックずつ計算する。CPU の上で別の CPU を回路ごと真似るので、速くはない。
どれだけ遅いかを、**1 秒に RISC-V の命令をいくつ実行するか**で測る。

測り方は、プログラムに仕掛ける。決まった数の命令ごとに出力ピンを 1 回反転するプログラムを RISC-V の機械語で書き、ピンの周期を AD3 の Logic で読む。
同じ機械語を 11-17 で実物の FPGA、11-18 で Pico 2 の中の本物の RISC-V の CPU でも走らせ、同じ測り方で比べる。

回路は 5-5 と同じブレッドボード (LED 4 個・DIP スイッチ・AD3) をそのまま使う。図は [5-5 の図1・図2](../05-soft-fpga-pico/05-clock-measure.md) を見る
(前の題と同じ基板にプログラムだけを足す題なので、回路図と実体配線図を再掲しない)。

## 決めたこと

| 項目 | 決め | 理由 |
| --- | --- | --- |
| 回路 | 11-13 の枠 (`rv_frame`) と PicoRV32。Verilog は替えない | PC・Pico 2・FPGA で同じ `.v` を使う |
| RAM の中身 | `initial` の代入の並び (`ram_init.vh`) で持つ。枠の `RV_RAM_INIT` を定義する | Pico 2 にはファイルが無く、`$readmemh` が使えない (5-26) |
| プログラム | Hello を出し、その後は 3004 命令ごとに出力ピンの 0 番を反転し続ける | 反転の周期から命令の速さが出る |
| クロック | 固定しない (主ループを空回し) | 測りたいのは、計算にかかる時間そのもの (5-5 と同じ) |
| UART | 1 ビット 16 クロック (`-GCLK_HZ=16 -GBAUD=1`) | クロックの周波数が決まっていないので、ボーレートは「クロック ÷ 16」としか言えない。測ってから Logic に入れる |
| ピン | GP16 = CLK (DIO0)、GP17 = 出力ピンの 0 番 (DIO1)、GP18 = TXD (DIO2)、GP19 = 出力ピンの 0 番の写し (DIO3) | 5-5 の `board.h` のまま。LED は GP5 が TXD、GP4 が出力ピン、GP3 が `trap`、GP2 が `halt` |
| 電源 | USB の 5 V から Pico 2 が 3.3 V を作る。GPIO は 3.3 V (0-3) | 5-5 と同じ |

## プログラム (RISC-V の機械語)

`blink.c`:

```c
/* blink.c  Hello を出してから、決まった数の命令ごとに出力ピンを反転し続ける (11-16)
   blink は番地を引数でもらうので、機械語はどこに置いても、どの CPU の出力ピンでも同じ物が使える (11-18) */
#define UART_TX (*(volatile unsigned int *)0xFFFFFFF8u)
#define PIN     ((volatile unsigned int *)0xFFFFFFF4u)

__attribute__((noinline)) void blink(volatile unsigned int *reg, unsigned int mask, unsigned int n)
{
    for (;;) {
        for (unsigned int i = n; i != 0; i--)
            __asm__ volatile ("");      /* 空のループを GCC に消させない */
        *reg = mask;                    /* 1 を書いたビットが反転する */
    }
}

int main(void)
{
    const char *s = "Hello, RISC-V!\n";
    while (*s)
        UART_TX = *s++;
    blink(PIN, 1, 1000);
    return 0;
}
```

11-13 と同じ `start.S`・`link.ld`・GCC の指定で機械語にする (108 バイト)。`blink` の部分は 6 命令である。

```text
00000014 <blink>:
  14:  00060793  addi  a5,a2,0
  18:  00079663  bne   a5,zero,24 <blink+0x10>
  1c:  00b52023  sw    a1,0(a0)
  20:  ff5ff06f  jal   zero,14 <blink>
  24:  fff78793  addi  a5,a5,-1
  28:  ff1ff06f  jal   zero,18 <blink+0x4>
```

- 内側のループは `bne`・`addi`・`jal` の 3 命令で、n = 1000 回まわる。反転 1 回の命令は 1 (`addi a5,a2,0`) + 3 × 1000 + 1 (飛ばない `bne`) + 1 (`sw`) + 1 (`jal`) = **3004 個**
- 出力ピンの番地 (0xFFFF_FFF4) は「1 を書いたビットが反転する」決まりにしてある (11-13)。プログラムは今の値を覚えなくてよい
- `blink` の 6 語には番地が 1 つも入っていない。飛び先は PC からの差で、ピンの番地は引数 (a0) でもらう。この 24 バイトを 11-18 でそのまま使う
- PicoRV32 では `bne` (飛ぶ) が 7 クロック、`addi` と `jal` が 4 クロック (11-13)。反転 1 回は 15 × 1000 + 19 = **15 019 クロック**。1 命令あたり 5.0 クロック

## Pico 2 のプログラム

作業用のフォルダと `board.h`・`CMakeLists.txt`・ビルドの部品は 5-5 と同じ ([5-1 の「ビルドする」](../05-soft-fpga-pico/01-verilator-on-pico.md#ビルドする))。次を足す。

| ファイル | 中身 | どこから |
| --- | --- | --- |
| `rv_frame.v` `rv_cpu.v` | 枠と PicoRV32 の差し口 | 11-13 (`sim/13-rv-frame.v`・`sim/13-rv-cpu-picorv32.v`) |
| `uart_tx.v` | UART の送信 | 7-1 |
| `picorv32.v` | PicoRV32 | `git clone https://github.com/YosysHQ/picorv32` |
| `ram_init.vh` | RAM の中身 | `python3 hex2init.py blink.hex ram > ram_init.vh` (5-26 の `hex2init.py`) |
| `lint.vlt` | PicoRV32 の中の lint の警告を外す | 下に載せる (`sim/16-rv-pico.vlt`) |
| `rv116.cpp` | 主ループ | 下に載せる |

`lint.vlt`:

```text
`verilator_config
// 借りた PicoRV32 の中の警告は見ない (自分の書いた枠と差し口だけ -Wall で見る)
lint_off -file "*picorv32.v"
// picorv32.v だけが `timescale を持つ。その知らせ
lint_off -rule TIMESCALEMOD
```

`verilate.sh` (5-5 の物の最後に、下の 2 行の `verilator` を足す):

```bash
#!/bin/sh
# Verilog を C++ にする (sfa-dev のコンテナの中で打つ)
set -e
rm -rf vlinc && cp -r /usr/local/share/verilator/include vlinc   # ランタイムのヘッダ
verilator --cc --no-timing --no-trace -Wall --prefix Vrv_frame --top-module rv_frame \
  -DRV_RAM_INIT -GCLK_HZ=16 -GBAUD=1 --Mdir v_rv_frame lint.vlt rv_frame.v rv_cpu.v uart_tx.v picorv32.v
```

`CMakeLists.txt` の最後に足す 1 行:

```cmake
add_soft_fpga(rv116 rv116.cpp rv_frame)
```

`rv116.cpp`:

```cpp
// 11-16 PicoRV32 を Pico 2 の Soft-FPGA で空回しする — クロックと出力ピンを AD3 で測る
#include "board.h"
#include "Vrv_frame.h"

int main() {
    board_init();
    static Vrv_frame top;

    top.rst = 1;                        // 4 クロックのリセット
    for (int i = 0; i < 4; i++) {
        top.clk = 0; top.eval();
        top.clk = 1; top.eval();
    }
    top.rst = 0;

    while (true) {
        gpio_put(PIN_CLK, 1);
        top.clk = 1; top.eval();        // 立ち上がり: PicoRV32 と枠が 1 クロック進む
        const unsigned p0 = top.pin & 1u;
        gpio_put(PIN_AUX, p0);          // 出力ピンの 0 番 (3004 命令ごとに反転)
        put_leds((top.halt << 3) | (top.trap << 2) | (p0 << 1) | top.txd);   // bit0 (GP18・GP5) が TXD
        gpio_put(PIN_CLK, 0);
        top.clk = 0; top.eval();        // 立ち下がり
    }
}
```

- 形は 5-5 の `clock55.cpp` と同じ。1 クロックは立ち上がりと立ち下がりの `eval()` 2 回で、CLK のピンの周期が 1 クロック
- `-DRV_RAM_INIT` で、枠は `$readmemh` の代わりに `ram_init.vh` を読み込む。`ram[0] = 32'h00001137;` から始まる 27 行で、残りの語は 0
- 5-1 の決まりは `-Wall` (警告が 1 つでもあれば止まる)。借りた PicoRV32 の警告は `lint.vlt` で外し、自分で書いた枠と差し口は `-Wall` のままにする
- MicroPython 版は書かない (Verilator の C++ を呼べない。5-1)

空のフォルダから 5-1 の手順でビルドし、`build/rv116.uf2` (123 392 バイト、text 65 444・bss 2 456 バイト) ができた。**実機では動かしていない。**
5-5 の 8 ビットのカウンタ (`clock55.uf2`、93 696 バイト) より 30 KB ほど大きい。増えたぶんが PicoRV32 と枠の C++ である。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0 (CLK)・DIO1 (出力ピン)・DIO2 (TXD) を Enable。DIO は 3.3 V で、Pico 2 の GPIO とそろう (0-4) |
| まず CLK を測る | 標本化 10 MHz、DIO0 の立ち上がりでトリガ。続く 2 つの立ち上がりにカーソルを置き、ΔX (Δ はデルタ) が 1 クロック (5-5 と同じ読み方) |
| 出力ピンを測る | 標本化 10 kHz、100 ms/div (窓 1 s)。DIO1 の立ち上がりでトリガ。続く 2 つの立ち上がりにカーソルを置く |
| TXD を読む | Pico 2 をリセットした直後に 1 度だけ出る。DIO2 の立ち下がりでトリガ (Single)。読み下しは UART、8N1、ボーレートは「測った CLK の周波数 ÷ 16」 |

## Logic に見えるはずの画面

**どちらの図も時間の目盛は仮** (1 クロックを 14 µs (マイクロ秒) と置いて描いた。実測ではない)。クロックの数は、シミュレーションと picoemu で数えた値である。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/logic/16-picorv32-soft-fpga-1.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図1 出力ピンは 30 038 クロックで 1 周期 (1 クロックを仮に 14 µs として描いた。実測ではない)
device: ad3
time: 100ms/div
start: -100ms
sample: 10kHz
signals:
  PIN0: dio1 edges -100ms=0 0ms=1 210.266ms=0 420.532ms=1 630.798ms=0 841.064ms=1
cursors: [0ms, 420.532ms]
trigger: PIN0 rising at 0s
```

</details>

- カーソルは続く 2 つの立ち上がりに置く。ΔX が出力ピンの 1 周期で、その間に RISC-V は 3004 × 2 = 6008 命令を実行する
- **1 秒の命令の数 = 6008 ÷ ΔX (秒)**。図の仮の値なら 6008 ÷ 0.4205 = 約 1.4 万命令/s になる (仮の目盛での計算で、測った値ではない)
- ΔX ÷ 30 038 が 1 クロックの平均。CLK で読んだ 1 クロックと合うかを見る

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/logic/16-picorv32-soft-fpga-2.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 リセット直後の TXD (1 クロックを仮に 14 µs。実測ではない)
device: ad3
time: 500us/div
start: -400us
sample: 1MHz
signals:
  TXD: dio2 edges -400us=1 0us=0 896us=1 1120us=0 1568us=1 1792us=0 2016us=1 2268us=0 2492us=1 2716us=0 2940us=1 3164us=0 3612us=1 4060us=0 4284us=1
decode:
  UART: uart TXD baud 4464 8N1 ascii
cursors: [0us, 2268us]
trigger: TXD falling at 0s
```

</details>

- 1 ビットは 16 クロック、1 字は 10 ビット × 16 = 160 クロック。次の字のスタートビットまでは 162 クロック (枠が ready を返して送り始めるまでの 2 クロック。11-13 と同じ)
- 図の `H` (0x48) と `e` (0x65) の間隔 ΔX = 2.268 ms は 162 × 14 µs。ボーレートの 4464 bps は 1 ÷ (16 × 14 µs)。**どちらも仮の値**で、実機では測った CLK の周波数から決める
- クロックを固定していないので、1 クロックの長さは少しずつ違う (5-10)。読み下しが化けるなら、5-7 の繰り返しタイマでクロックを固定してから読む

## 見るべき値

クロックと命令の数は、シミュレーションと picoemu で数えた値。時間は**測っていない** (空欄は測って書く)。

| 測る所 | 見るべき値 | 分かること |
| --- | --- | --- |
| 出力ピンの反転から反転まで | 15 019 クロック・3004 命令 (シミュレーションの値。picoemu でも 15 019 クロック) | プログラムどおりに命令を実行している |
| CLK の周期 | (測って書く) µs | PicoRV32 と枠の 1 クロックを Cortex-M33 が計算する時間 |
| CLK の周波数 | (測って書く) kHz | Soft-FPGA のクロック |
| 出力ピンの周期 (図1 の ΔX) | (測って書く) ms。CLK の周期 × 30 038 になるはず | 2 つの測り方が合うか |
| 1 秒の命令の数 | 6008 ÷ ΔX (秒) = (測って書く) 命令/s | **Soft-FPGA の上の RISC-V の速さ** |
| TXD の 1 ビット | CLK の周期 × 16 = (測って書く) µs | ボーレートは CLK の周波数 ÷ 16 |
| TXD の字 | `Hello, RISC-V!` と改行 (picoemu で GP18 から読み戻した) | リセットの直後に 1 度だけ出る |
| LED | GP4 の LED が出力ピンと一緒に点滅する。GP5 (TXD) は点いたまま。GP3・GP2 は消えたまま | `trap` も `halt` も起きていない |

測る前の見積りを書いておく。picoemu で数えると、1 クロックは Cortex-M33 の約 1161 命令だった (起動の命令を含む平均)。
Pico 2 は 150 MHz で、1 命令を 1〜2 サイクルと**仮定**すると、1 クロックは 8〜15 µs、クロックは 65〜130 kHz になる。
1 命令は 5.0 クロックなので、**RISC-V の命令は 1 秒に 1.3 万〜2.6 万個**という見積りになる。出力ピンは 0.23〜0.46 s の周期で、LED の点滅が目で見える。
実物の FPGA (11-17) は同じ機械語を 1 秒に 540 万命令で回す。見積りが合っていれば、Soft-FPGA はその 200〜400 分の 1 である。

## シミュレーションでの確かめ (対象外を含む)

手元の xPack GNU RISC-V Embedded GCC 15.2.0・Verilator 5.042・iverilog 12 で `bash sim/16-rv-pico-run.sh` を走らせた。次の 2 つを順に行う。

1. `blink.c` を機械語にして置いてある `sim/16-blink.hex` と比べ、PicoRV32 を差した枠 (11-13 の試験台) で反転の間隔を数える
2. 本文の `rv116.cpp` と 5-5 の `board.h` を Markdown から取り出し、本文の `verilate.sh` と同じ指定で C++ にして、替え玉の GPIO (`05-soft-fpga-pico/sim/pcstub`) で PC で 10 万クロック回す (`sim/16-rv-pico-pc.cpp`)

```text
PASS 16-blink.hex は作り直した物と同じ (108 バイト)
UART: "Hello, RISC-V!\n" (15 字、フレーミングの誤り 0)
命令 12086 個: ADDI 4026 LBU 15 SW 20 BEQ 0 BNE 4019 LUI 1 JAL 4005 JALR 0 ほか 0
最初のスタートビット: 54 クロックめ。UART を待ったのは 32438 クロック
ピン 0 の 2 回めの反転: 62895 クロックめ。前の反転から 15019 クロック、3004 命令
ピン 0 の 3 回めの反転: 77914 クロックめ。前の反転から 15019 クロック、3004 命令
ピン 0 の 4 回めの反転: 92933 クロックめ。前の反転から 15019 クロック、3004 命令
ピン 0 が 4 回変わったので終えた (92938 クロック)
PASS 反転の間隔は 15019 クロック・3004 命令
PASS verilate.sh と同じ指定で C++ にできた (-Wall、警告 0 件)
PASS TXD (GP18) から読んだ字: Hello, RISC-V!\n (15 字)
PASS 出力ピン (GP17) の反転 6 回。1 回めは 17356 番めの立ち上がり、間隔は 15019 クロック
PASS LED (GP4・GP5) は GP19・GP18 と同じ値
参考: PC では 99999 クロックに 0.007 s (1 秒に約 1340 万クロック)
ALL PASS
```

`.uf2` は本文の Docker イメージ (`sfa-dev:local` の Verilator 5.048、`wb-pico-sdk` の Pico SDK 2.2.0) でビルドした。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 機械語 | 108 バイト。`blink` は 6 命令 | 同じ。作り直した `.hex` は `16-blink.hex` と一致 | 合った |
| 反転の間隔 (PicoRV32、iverilog) | 15 019 クロック・3004 命令 | 2〜4 回めの反転とも同じ | 合った |
| `verilate.sh` の指定での変換 (`-Wall`、`lint.vlt`) | 警告 0 件 | 0 件 (Verilator 5.042 と 5.048) | 合った |
| PC で回した `rv116.cpp` | TXD は `Hello, RISC-V!` と改行、反転は 15 019 クロックごと | 同じ (10 万クロックで反転 6 回) | 合った |
| `.uf2` の大きさ | 123 392 バイト、text 65 444 | 同じ | 合った |

PC では同じ C++ が 1 秒に 1200〜1300 万クロック回った (参考。走らせるたびに変わる。Pico 2 の速さではない)。
1 回めの反転が 17 356 クロックめと早いのは、UART の 1 ビットが 16 クロックで、Hello の待ちが短いため (27 MHz・115 200 bps の試験台では 47 876 クロックめ)。

### エミュレータ (picoemu) での確かめ

picoemu (5-2 と同じ、`danish9661/pico-emulator` の `b83786f` に `05-soft-fpga-pico/sim/picoemu-m33.patch` を当てた版。Docker の `wb-picoemu` に入っている) に `rv116.uf2` を載せ、
Cortex-M33 で 2 億命令ぶん実行した。確かめは `python3 -I sim/16-rv-picoemu.py --picoemu picoemu --uf2 rv116.uf2`。

```text
PASS TXD (GP18) から読んだ字: 'Hello, RISC-V!\n'
PASS 出力ピン (GP17) の反転の間隔: [15019] クロック (期待 15019)。反転は 11 回
参考: CLK の立ち上がり 172178 回で Cortex-M33 の 200000000 命令 = 1 クロックあたり約 1161 命令
参考 (対象外): picoemu のモデルの時刻で 1 クロック 13.96 µs
ALL PASS
```

| 項目 | 本文の数字 | picoemu の結果 | 判定 |
| --- | --- | --- | --- |
| `.uf2` が動くか | (ビルドまで) | 主ループが回り、CLK が 172 178 回立ち上がった | 動いた |
| TXD の字 | `Hello, RISC-V!` と改行 | GP18 を 16 クロック 1 ビットで読み戻して同じ | 合った |
| 反転の間隔 | 15 019 クロック | 11 回の反転の間隔が全部 15 019 | 合った |
| 1 クロックの命令の数 | 約 1161 (見積りの元) | 2 億 ÷ 172 178 | 参考 |
| 1 クロックの時間 | 測って書く | モデルの時刻で 13.96 µs。図の仮の目盛 (14 µs) はこの値を丸めた | 対象外 (実時間) |

確かめられなかったもの。

- 実機の 1 クロックの時間と、1 秒の命令の数 (AD3 で測る)。見積りの「1 命令 1〜2 サイクル」は仮定で、確かめていない
- AD3 の UART の読み下しが、固定していないクロックで読めるか

## プログラムでの確かめ

本文の `rv116.cpp` を PC で動かし、本文の表と同じ量 (TXD の字・反転の間隔) を突き合わせた。**実機では動かしていない。**

| 見た物 | 結果 | 道具 |
| --- | --- | --- |
| TXD (GP18) の字 | `Hello, RISC-V!` と改行 | C++: 5-5 の替え玉の GPIO (`sim/16-rv-pico-pc.cpp`)・picoemu (Cortex-M33) |
| 出力ピン (GP17) の反転の間隔 | 15 019 クロック | 同上 |
| LED の GP4・GP5 が GP19・GP18 と同じ値か | 同じ | C++: 替え玉の GPIO |

このプログラムは Verilator の出す C++ (`Vrv_frame.h`) を呼ぶので、`tests/pico/` の層 A (Pico SDK のモック + gcc) では組めない。
第 5 章の題と同じく、題の `sim/` の替え玉と picoemu で確かめた。

見ていない物: AD3 で見た波形・配線・実時間

## 出典

- 自作。CPU は [PicoRV32](https://github.com/YosysHQ/picorv32) (YosysHQ、ISC ライセンス)。枠は 11-13
- Verilator の C++ を Pico SDK でビルドする手は 5-1 ([Soft-FPGA-Reversi](https://github.com/tommie-jp/Soft-FPGA-Reversi) の `firmware/src/`)、ピンの割り当ては 5-5、`initial` に埋める手は 5-26
- エミュレータは [picoemu](https://github.com/danish9661/pico-emulator) (danish9661、MIT)。当てた直しは 5-2

参考: [RISC-V (Wikipedia)](https://ja.wikipedia.org/wiki/RISC-V)
