---
book: fpga
chapter: 0
id: 0-9
title: Debug Probe で Pico 2 に書き込み、UART のログを見る
tier: 200
source: 自作
board: BB
device: PICO
---

# 0-9 Debug Probe で Pico 2 に書き込み、UART のログを見る

> [!WARNING]
> **この題は実機で組んでいない。** Pico 2 のプログラムは `.elf` と `.uf2` までのビルドと PC のモックで確かめたが、
> Debug Probe で書き込んで動かしてはいない。「見るべき値」は計算値か目安で、測った値ではない。

0-2 では、BOOTSEL ボタンを押しながら USB をつなぎ、出てきたドライブに `.uf2` をコピーして書き込んだ。
書き直すたびにボタンを押して USB を挿し直すのは手間で、ブレッドボードの配線も揺れる。
**Raspberry Pi Debug Probe** を使うと、Pico 2 の SWD (書き込みとデバッグの専用のピン) から書き込める。
同じ Probe は、Pico 2 の UART を PC のシリアルポートとして見せるので、`printf` のログも読める。

この題では、1 秒ごとに `tick 0`・`tick 1`… と 1 行を出すプログラムを、Probe で書き込み、Probe の UART で読む。
同じ線 (GP0) を AD3 の Logic にもつなぎ、Protocol (UART の読み下し) で同じ字が読めることを確かめる。第 5 章から先の Pico 2 の題は、この形でログを見る。

## 説明

- Probe の口は 2 つある。**D** (SWD) は Pico 2 の端の 3 つのパッド (SWCLK・GND・SWDIO) へ、**U** (UART) は Pico 2 の 1〜3 番のピン (GP0・GP1・GND) へつなぐ
- UART は **TX と RX を入れ違いに**つなぐ。Probe の TX (Probe が送る) を Pico 2 の GP1 (UART0 の RX) へ、Pico 2 の GP0 (UART0 の TX) を Probe の RX へ
- Probe の I/O は 3.3 V で、Pico 2 のピンと同じ (0-3)。Probe は PC の USB から、Pico 2 は自分の USB から電源を取る。2 つの GND は Probe の線でつながる
- SWD で書くのは `.elf` (`.uf2` ではない)。書き込みの道具は OpenOCD で、Pico 2 (RP2350) の設定 `target/rp2350.cfg` は Raspberry Pi の OpenOCD にある
- `printf` の行の終わりの `\n` は、Pico SDK が `\r\n` (CR と LF) に直して送る (SDK の既定 `PICO_STDIO_DEFAULT_CRLF` が 1)。1 行 `tick 0` は 8 字になる
- 115200 bps の 8N1 は、1 ビット 8.68 µs、1 字 10 ビットで 86.8 µs。ブレッドボードに出す信号 (3 MHz 以下) の範囲に収まる

## 部品

| 記号 | 部品 | 数 | 役目 |
| --- | --- | --- | --- |
| MCU | Raspberry Pi Pico 2 (ピンヘッダ付き) | 1 | プログラムを動かす |
| PROBE | Raspberry Pi Debug Probe (付属のケーブル 2 本) | 1 | SWD で書き込む・UART を PC に見せる |
| AD | Analog Discovery 3 | 1 | Logic と Protocol で GP0 を読む |
| — | ブレッドボード (full) | 1 | Pico 2 を挿す |
| — | ジャンパ線 | 2 | AD3 の DIO0 と GND |
| — | USB ケーブル (micro-B) | 2 | Pico 2 と PC、Probe と PC |

電源は 3.3 V (Pico 2 の中で USB の 5 V から作る)。教科書の既定の 5 V から外すのは、Pico 2 のピンに 5 V を入れないため (0-3)。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/00-tools/circuit/09-debug-probe-uart.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 Debug Probe の U を UART0 (GP0・GP1) に。AD3 の DIO0 は GP0 を読む
parts:
  MCU: pico2 3,8 mirror
  DP:
    type: device
    at: 10,4.8
    label: Debug Probe (U)
    pins: [RX, TX, UGND]
  AD:
    type: device
    at: 16,4.4
    label: AD3
    pins: [DIO0, GND]
  G1: ground 7,5.8
  G2: ground 14.4,5.6
wires:
  - MCU.GP0 -- 6,4.4
  - 6,4.4 -| DP.RX
  - MCU.GP1 -| DP.TX
  - MCU.GND3 -- 7,5.2
  - 7,5.2 -| DP.UGND
  - 7,5.2 -- 7,5.8
  - 6,4.4 -- 6,3.6 -- 14.4,3.6 -- 14.4,4.4
  - 14.4,4.4 -| AD.DIO0
  - 14.4,4.8 -| AD.GND
  - 14.4,4.8 -- 14.4,5.6
style:
  pitch: 1.2
```

</details>

- Pico 2 の UART0 は GP0 (TX)・GP1 (RX)。Probe の U の 3 本と、AD3 の DIO0 (GP0 を読む) と GND をつなぐ
- AD3 は GP0 を読むだけで、何も出さない
- SWD の 3 本 (図 3) は、回路図の記号の Pico 2 にパッドが無いので描いていない。つながりは図 3 で見る

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/00-tools/breadboard/09-debug-probe-uart-1.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 Probe の U を GP0・GP1・GND に、AD3 を GP0 と GND の列に
board: full
parts:
  MCU: pico2 @ h15 use=GP0:UART0_TX,GP1:UART0_RX
  W1:
    type: usb-cable
    from: MCU.USB
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, GND]
  PROBE:
    type: device
    model: RPI-DEBUG-PROBE
    at: bottom
    pins: [TX, UGND, RX]
wires:
  - PROBE.TX -- j16
  - PROBE.RX -- j15
  - PROBE.UGND -- j17
  - AD.DIO0 -- i15 white
  - AD.GND -- i17 black
```

</details>

- `pico2 @ h15` は USB を左に向けた向き。下の行の 15 列が 1 番ピン (GP0)、16 列が 2 番 (GP1)、17 列が 3 番 (GND)
- Probe の U の線は j 行に、AD3 の線は i 行に挿す。同じ列の i 行と j 行は基板の中でつながっている
- Probe の線は付属のケーブルの色 (橙が TX、黒が GND、黄が RX)。AD3 の DIO0 は白、GND は黒。赤は使わない (電源を配らない)
- Probe は下の帯で 180 度回した姿 (U が右) になる。Probe の口の並び (TX・GND・RX) と Pico 2 のピンの並び (GP0・GP1・GND) が合わないので、Probe の黒と橙が 1 か所で交わる。実物でもケーブルはここでねじれる
- AD3 の GND の黒は、Probe の黄と橙の上を越える。線どうしはつながっていない

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/00-tools/breadboard/09-debug-probe-uart-2.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図3 Debug Probe の D を SWD のパッドに (SWCLK・GND・SWDIO)
board: full
parts:
  MCU: pico2 @ h15
  W1:
    type: usb-cable
    from: MCU.USB
  PROBE:
    type: device
    model: RPI-DEBUG-PROBE
    at: top
    pins: [SC, DGND, SD]
wires:
  - PROBE.SC -- MCU.SWCLK
  - PROBE.DGND -- MCU.SWGND
  - PROBE.SD -- MCU.SWDIO
```

</details>

- SWD のパッドは穴に挿さらない。パッドに 3 ピンのピンヘッダを半田付けしておき、Probe の付属のケーブルのうち、先が 0.1 インチのソケットの物を挿す
- パッドは USB と反対の端に、上から SWDIO・GND・SWCLK の順に並ぶ。Probe の口は左から SC・GND・SD なので、橙 (SC) と黄 (SD) が 1 か所で交わる
- 図 2 と図 3 は同じ Pico 2 で、Probe も 1 台。口ごとに図を分けた (1 枚にすると、どちらかの線が基板を縦断する)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0 を Enable。標本化は 10 MS/s。トリガは DIO0 の立ち下がり (字の始まりのスタートビット) |
| Protocol (UART) | RX を DIO0、115200 bps、8 ビット、パリティなし、ストップ 1 (8N1)。Logic の画面に読み下しを重ねる |
| PC のシリアルポート | Probe の U が出すポート (Linux なら `/dev/ttyACM0` など)、115200 bps |

標本化 10 MS/s は、1 ビット 8.68 µs を 86 点ほどで描く。速すぎる設定ではないが、1 行 (約 0.7 ms) と次の行 (1 s 後) を同じ画面に入れるなら、1 MS/s に下げる。

## Pico 2 のプログラム

プログラムは **C/C++ (Pico SDK) を第 1、MicroPython を第 2** として並べる。どちらも 1 秒ごとに `tick 0`・`tick 1`… を UART0 に出す。

### C/C++ (Pico SDK)

`main.c`:

```c
#include <stdio.h>
#include "pico/stdlib.h"

int main(void) {
    stdio_init_all();             // UART0 (GP0 が TX・GP1 が RX、115200 bps) に printf を出す
    for (int n = 0; ; n++) {
        printf("tick %d\n", n);   // \n は SDK が \r\n に直して送る
        sleep_ms(1000);
    }
}
```

`CMakeLists.txt`:

```cmake
cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD pico2 CACHE STRING "Board type")
include(pico_sdk_import.cmake)
project(tick C CXX ASM)
pico_sdk_init()
add_executable(tick main.c)
target_link_libraries(tick pico_stdlib)
pico_enable_stdio_uart(tick 1)
pico_enable_stdio_usb(tick 0)
pico_add_extra_outputs(tick)
```

- `pico_enable_stdio_uart(tick 1)` が、`printf` の行き先を UART0 にする。USB のシリアル (`pico_enable_stdio_usb`) は使わない (5-14 で使う)
- ビルドの打ち方は 0-2 と同じ。`build/tick.elf` (SWD で書く) と `build/tick.uf2` (BOOTSEL で書く) の両方ができる

### Debug Probe で書き込む

```bash
# WSL2 の bash
openocd -f interface/cmsis-dap.cfg -f target/rp2350.cfg -c "adapter speed 5000" \
    -c "program build/tick.elf verify reset exit"
```

- `interface/cmsis-dap.cfg` は Probe (CMSIS-DAP という決まりで話す) の設定、`target/rp2350.cfg` は Pico 2 の RP2350 の設定
- `program … verify reset exit` は、書いて、読み戻して比べ、Pico 2 をリセットして動かし、OpenOCD を終える
- Raspberry Pi の資料の例は Pico (RP2040) 向けで `target/rp2040.cfg` と書いてある。Pico 2 では `rp2350.cfg` に替える
- OpenOCD は Raspberry Pi の版 (VS Code の Pico の拡張に入っている物、または raspberrypi/openocd を自分でビルドした物) を使う。Linux では、USB の権限が無いと `sudo` が要る

### ログを読む

```bash
# WSL2 の bash
minicom -b 115200 -o -D /dev/ttyACM0
```

`tick 0`・`tick 1`… が 1 秒ごとに 1 行ずつ出る。`minicom` は Ctrl-A の次に X で終える。Windows では Probe の COM ポートを Tera Term などで 115200 bps で開く。

### MicroPython

MicroPython は `.uf2` を BOOTSEL で書く (SWD では書かない)。対話の画面 (REPL) は USB にあるので、UART0 には `machine.UART` で明示して出す。**実行していない (未確認)。**

```python
from machine import UART, Pin
from time import sleep_ms

uart = UART(0, baudrate=115200, tx=Pin(0), rx=Pin(1))

n = 0
while True:
    uart.write(b'tick %d\r\n' % n)   # C 版と同じ並び (CR と LF を自分で付ける)
    n += 1
    sleep_ms(1000)
```

## Logic に見えるはずの画面

1 行 `tick 0` の 8 字が GP0 に出る所を、DIO0 の立ち下がり (最初の字のスタートビット) でトリガして見る。
8 字が隙間なく続くと仮定して描いた計算の図で、測った波形ではない (UART の送り出しの FIFO は 32 字ぶんあり、8 字はまとめて入る、という見積り)。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/00-tools/logic/09-debug-probe-uart.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図4 GP0 (TX) に出る 1 行 "tick 0" と CR・LF (115200 bps、8N1)
device: ad3
time: 80us/div
sample: 10MHz
signals:
  TX: dio0 pattern 110001011101010010110101100011010110101101000000100100000110010101100001001010000111 bit 8.681us
decode:
  UART: uart TX baud 115200 8N1 ascii
cursors: [17.362us, 104.172us]
trigger: TX falling at 17.362us
```

</details>

- X1 は `t` のスタートビットの始まり (17.36 µs)、X2 は次の `i` の始まり (104.17 µs)。ΔX = 86.81 µs が 1 字 (10 ビット) の長さ
- 最後の 2 字 `0x0D` (CR)・`0x0A` (LF) が、SDK が `\n` から作った行の終わり
- 1 行は 8 × 86.81 = 694 µs ほど。次の行は 1 秒後に来る

## 見るべき値

実機で測っていない。計算値と目安。

| 測る所 | 見るべき値 | 分かること |
| --- | --- | --- |
| OpenOCD の終わり | `** Verified OK **` などの確認の行 (目安。測って書く) | SWD で書けて、読み戻しも合った |
| PC のシリアルの画面 | `tick 0`・`tick 1`・`tick 2`… (計算値) | Probe の U が Pico 2 の UART0 を PC に見せている |
| Protocol の読み下し | `t` `i` `c` `k` ` ` `0` `0x0D` `0x0A` (計算値) | AD3 でも同じ字が読める。行の終わりは CR と LF |
| 1 字の長さ (ΔX) | 86.81 µs (計算値。10 ビット ÷ 115200 bps) | ボーレートが 115200 bps |
| 行と行の間 | 1 s 前後 (目安。`sleep_ms(1000)` に `printf` の時間が加わる) | 測って書く |
| H の電圧 | 3.3 V 前後 (目安) | Probe の I/O と Pico 2 のピンが 3.3 V でそろう |

- Protocol で字が化けたら、まずボーレート (115200) と 8N1 を見直す。次に AD3 の GND がつながっているかを見る (0-4)
- PC の画面に何も出ないときは、TX と RX の入れ違い (図 2 の黄と橙) を確かめる

## シミュレーションでの確かめ (対象外)

Pico 2 の C / MicroPython と Debug Probe・AD3 の題で、Verilog は無い。確かめたのは次のとおり。

- 0-2 の Docker (`wb-pico-sdk`、Pico SDK 2.2.0) で、本文の `main.c` と `CMakeLists.txt` から `tick.elf` (394,444 バイト) と `tick.uf2` (31,744 バイト) ができた
- `PICO_STDIO_DEFAULT_CRLF` の既定が 1 であることは、Pico SDK 2.2.0 の `pico_stdio` の `stdio.h` で確かめた
- 図 4 の 8 字の並びは、`tick 0` と CR・LF を 8N1 のビットに直して作った。logic フェンスの読み下しが 8 字を同じ順で返し、ΔX が 86.81 µs になった

OpenOCD での書き込み、Probe のシリアル、AD3 での測定は、実機が要るので確かめていない。

## プログラムでの確かめ

本文のプログラムを PC で動かし、本文の表と同じ量を突き合わせた (`npm run pico:test`)。**実機では動かしていない。**

| 見た物 | 結果 | 道具 |
| --- | --- | --- |
| C の `printf` | 3.5 s で `tick 0`〜`tick 3` の 4 行、1 s ごと | C: Pico SDK のモック |
| MicroPython の `uart.write` | 115200 8N1・GP0 TX・GP1 RX、3.5 s で 4 行 (`tick 0\r\n` から)、1 s 間隔 | MicroPython: `machine` のスタブ |

見ていない物: SDK が `\n` を `\r\n` に直すこと (モックは直さない)・OpenOCD・Probe・AD3 で見た波形

## 出典

自作。Debug Probe のつなぎ方・OpenOCD の打ち方・`minicom` の打ち方は、Raspberry Pi の Debug Probe の資料
([raspberrypi/documentation](https://github.com/raspberrypi/documentation) の `microcontrollers/debug-probe`)。
RP2350 の設定 `rp2350.cfg` は [raspberrypi/openocd](https://github.com/raspberrypi/openocd) の `tcl/target`。
CR と LF の既定は [raspberrypi/pico-sdk](https://github.com/raspberrypi/pico-sdk) の 2.2.0。Probe のピンの並びと線の色は tommie-fence の部品の表による。
