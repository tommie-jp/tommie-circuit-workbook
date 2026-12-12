---
book: fpga
chapter: 5
id: 5-20
title: 速い所を PIO に任せる — UART の送信
tier: 200
source: 自作
board: BB
device: PICO
---

# 5-20 速い所を PIO に任せる — UART の送信

> [!WARNING]
> **この題は実機で組んでいない。** Pico 2 のプログラムは `.uf2` までビルドし、Verilog と主ループを PC で、PIO のプログラムを PIO のエミュレータで確かめたが、実機には書き込んでいない。
> AD3 で読む字と 1 ビットの長さは設計値と計算値で、測っていない。

7-1 では UART の送信をまるごと Verilog で書き、1 ビットを Soft-FPGA の 16 クロックで刻んだ。4800 bps でも 1 クロックを 13 µs (マイクロ秒) にする必要があり、5-9 で測る上限に近い。
115 200 bps なら 1 ビットは 8.68 µs で、1 クロックの計算よりずっと短く、Soft-FPGA では刻めない。

そこで仕事を分ける。**何を送るか (遅い所) は Verilog** が決め、**ビットを刻む (速い所) は Pico 2 の PIO** がする。PIO は小さな命令列を自分のクロックで回す I/O の部品で、CPU の計算の長さに左右されない。
Soft-FPGA のクロックは 5-7 のタイマで 1 kHz のままにする。

| 決め | 内容 |
| --- | --- |
| 回路 (`hello_pio.v`) | 7-1 の `hello_top` から `uart_tx` を外した物。0.5 s ごとに `Hi\r\n` の 4 字を、`start` を 1 クロック立てて 1 字ずつ渡す |
| Soft-FPGA のクロック | 1 kHz (5-7 と同じく半周期 500 µs のタイマ割り込み)。CLK は GP16 |
| PIO | `tx8n1.pio` (6 命令)。1 ビット = PIO の 8 サイクル。分周で 115 200 bps にする |
| TX のピン | GP17 (5-5 の AUX)。AD3 の DIO1 で読む |
| つなぎ目 | 立ち上がりの `eval()` の後に `start` が 1 なら、`data` を PIO の送りの箱 (FIFO) に入れる。箱が満杯なら `full` を 1 にして待たせる |

## 図を載せない理由

回路図と実体配線図は載せない。5-5 の図1・図2 のブレッドボードをそのまま使い、AUX (GP17) の線を TX として読むだけだから。
LED と DIP スイッチはこの題では使わない。

## 部品

5-5 と同じ。電源は 3.3 V (Pico 2 の GPIO。5 V を入れない理由は 0-3)。

## Verilog

`hello_pio.v`:

```verilog
// 0.5 s ごとに "Hi\r\n" の 4 字を、1 字ずつ PIO に渡す (7-1 の hello_top から uart_tx を外した物)
module hello_pio #(
    parameter CLK_HZ = 1000        // Soft-FPGA のクロック (5-7 のタイマで 1 kHz)
) (
    input            clk,
    input            rst,
    input            full,         // PIO の送りの箱が満杯
    output reg [7:0] data,         // 渡す字
    output reg       start         // 1 のクロックで data を渡す
);
    localparam integer HALF = CLK_HZ / 2;                 // 0.5 s のクロック数
    localparam integer W    = $clog2(HALF);

    reg [W-1:0] tcnt;    // 0.5 s を数える
    reg [2:0]   idx;     // 次に渡す字の番号。4 で渡し終わり

    function [7:0] msg(input [2:0] i);
        case (i)
            3'd0:    msg = "H";
            3'd1:    msg = "i";
            3'd2:    msg = 8'h0D;    // \r
            default: msg = 8'h0A;    // \n
        endcase
    endfunction

    always @(posedge clk)
        if (rst) begin
            tcnt  <= {W{1'b0}};
            idx   <= 3'd4;           // 渡さない
            start <= 1'b0;
            data  <= 8'h00;
        end else begin
            start <= 1'b0;
            if (tcnt == HALF[W-1:0] - 1'b1) begin
                tcnt <= {W{1'b0}};
                idx  <= 3'd0;        // 0.5 s ごとに 1 行を渡し始める
            end else
                tcnt <= tcnt + 1'b1;

            if (idx != 3'd4 && !full && !start) begin
                data  <= msg(idx);
                start <= 1'b1;
                idx   <= idx + 3'd1;
            end
        end
endmodule
```

- 字を渡すのは `full` が 0 で、前のクロックに渡していないとき。だから字は **2 クロックに 1 字**、1 kHz なら 2 ms ごとに出る
- 1 字の UART は 10 ビット = 86.8 µs で、2 ms の間に送り終わる。箱が満杯になることは、この速さでは無い

lint は警告なしで通る (`verilator --lint-only -Wall -GCLK_HZ=1000 hello_pio.v`)。

## PIO のプログラム

`tx8n1.pio`:

```text
; tx8n1.pio — 1 字を 8N1 (スタート 1・データ 8・ストップ 1) で送る。1 ビット = 8 サイクル
.program tx8n1
.wrap_target
    pull block          ; 字を待つ。待つ間、線は 1 (アイドル)
    set x, 7            ; 8 ビットを数える
    set pins, 0 [7]     ; スタートビット 0 (8 サイクル)
bitloop:
    out pins, 1 [6]     ; データを下位から 1 ビット (7 サイクル)
    jmp x-- bitloop     ; ここまでで 8 サイクル
    set pins, 1 [7]     ; ストップビット 1 (8 サイクル)
.wrap
```

| 区間 | サイクル | 線 |
| --- | --- | --- |
| `pull` と `set x` | 字を待つ間と 2 サイクル | 1 (アイドルかストップの続き) |
| スタートビット | 8 | 0 |
| データ 8 ビット | 8 × 8 (`out` の 7 と `jmp` の 1) | 下位ビットから |
| ストップビット | 8 (次の字があれば `pull` と `set x` の 2 を足して 10) | 1 |

PIO のクロックは、システムのクロック 150 MHz を 150 000 000 ÷ (8 × 115 200) = 162.76 で割って作る。
分周は整数と 1/256 の刻みなので 162 + 195/256 = 162.762 になり、出るのは 115 199 bps (−0.0008 %、計算値)。1 ビットは 8.681 µs。
ずれは 7-6 で見る許容 (数 %) よりずっと小さい。

## Pico 2 のプログラム

作業用のフォルダと `board.h` は 5-5 のまま。ビルドは [5-1 の「ビルドする」](01-verilator-on-pico.md#ビルドする)。

`uart520.cpp`:

```cpp
// 5-20 速い所を PIO に任せる — 字は 1 kHz の Soft-FPGA が決め、ビットは PIO が刻む
#include "board.h"
#include "hardware/pio.h"
#include "hardware/clocks.h"
#include "tx8n1.pio.h"
#include "Vhello_pio.h"

constexpr uint PIN_TX = PIN_AUX;    // GP17 → AD3 の DIO1
constexpr uint32_t BAUD = 115200;
constexpr int64_t HALF_US = 500;    // Soft-FPGA のクロックは 1 kHz (5-7)

static Vhello_pio top;
static const PIO g_pio = pio0;
static const uint g_sm = 0;
static unsigned g_clk = 0;

static void tx_init() {
    const uint offset = pio_add_program(g_pio, &tx8n1_program);
    pio_sm_config c = tx8n1_program_get_default_config(offset);
    sm_config_set_out_pins(&c, PIN_TX, 1);
    sm_config_set_set_pins(&c, PIN_TX, 1);
    sm_config_set_out_shift(&c, true, false, 32);     // 右へ送る (下位ビットから)。自動の pull なし
    sm_config_set_fifo_join(&c, PIO_FIFO_JOIN_TX);    // 送りの箱を 8 段にする
    sm_config_set_clkdiv(&c, (float)clock_get_hz(clk_sys) / (8.0f * BAUD));   // 1 ビット = 8 サイクル
    pio_gpio_init(g_pio, PIN_TX);
    pio_sm_set_pins_with_mask(g_pio, g_sm, 1u << PIN_TX, 1u << PIN_TX);     // 始めはアイドルの 1
    pio_sm_set_pindirs_with_mask(g_pio, g_sm, 1u << PIN_TX, 1u << PIN_TX);
    pio_sm_init(g_pio, g_sm, offset, &c);
    pio_sm_set_enabled(g_pio, g_sm, true);
}

static bool on_half(repeating_timer_t*) {
    g_clk ^= 1u;
    gpio_put(PIN_CLK, g_clk);
    top.full = pio_sm_is_tx_fifo_full(g_pio, g_sm);
    top.clk = g_clk;
    top.eval();
    if (g_clk && top.start) pio_sm_put(g_pio, g_sm, top.data);   // 字を PIO の箱へ
    return true;
}

int main() {
    board_init();
    tx_init();
    top.rst = 1;
    top.clk = 0; top.eval();
    top.clk = 1; top.eval();
    top.clk = 0; top.eval();
    top.rst = 0;

    repeating_timer_t timer;
    add_repeating_timer_us(-HALF_US, on_half, nullptr, &timer);
    while (true) tight_loop_contents();
}
```

- `board_init` が GP17 を CPU の出力にした後で、`pio_gpio_init` が PIO の出力に切り替える
- `sm_config_set_fifo_join` で受けの箱を送りに回し、送りの箱を 4 段から 8 段にする
- `pio_sm_put` は箱が満杯だと待つ。`full` を見て Verilog の側で待たせるので、割り込みの中で待つことは無い

`verilate.sh` と `CMakeLists.txt` の最後に次を足す。`pico_generate_pio_header` が `pioasm` で `tx8n1.pio` を `tx8n1.pio.h` (命令の並びと `tx8n1_program_get_default_config`) にする。

```bash
# WSL2 の bash
verilator --cc --no-timing --no-trace -Wall --prefix Vhello_pio -GCLK_HZ=1000 --Mdir v_hello_pio hello_pio.v
```

```cmake
add_soft_fpga(uart520 uart520.cpp hello_pio)
pico_generate_pio_header(uart520 ${CMAKE_SOURCE_DIR}/tx8n1.pio)
target_link_libraries(uart520 hardware_pio)
```

5-1 の手順でビルドし、`build/uart520.uf2` (95 744 バイト) ができた。`arm-none-eabi-size` は text 51 576・bss 2 468 バイト。**実機では動かしていない。**

## 計器の設定

計器は AD3 の Logic と Protocol。

| 計器 | 設定 |
| --- | --- |
| Logic | DIO1 (TX)・DIO0 (CLK) を Enable。図1 は標本化 10 MHz、10 µs/div。DIO1 に UART の読み下し (115 200 bps・8N1) を足す |
| Logic のトリガ | DIO1 の立ち下がり (スタートビット) |
| カーソル | スタートビットの真ん中 (4.34 µs) と、次のビットの真ん中 (13.02 µs)。ΔX (Δ はデルタ) が 1 ビット |
| Protocol | UART、DIO1 を RX、115 200 bps・8N1。`Hi` が 0.5 s ごとに 1 行ずつ並ぶ |
| 字の間 | 時間軸を 1 ms/div にして、字の始まりが CLK の何周期ごとかを数える |

## Logic に見えるはずの画面

図1 は PIO のエミュレータで確かめた 'H' のビットの並びを、計算した 1 ビット (8.68 µs) で描いた。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/05-soft-fpga-pico/logic/20-pio-uart-tx.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図1 PIO が刻む 'H' (0x48) の 1 字。1 ビット 8.68 µs (115 200 bps)
device: ad3
time: 10us/div
start: -10us
sample: 10MHz
signals:
  TX: dio1 pattern 10000100101 bit 8.6806us from -8.6806us
decode:
  Serial: uart TX baud 115200 8N1 ascii
cursors: [4.34us, 13.02us]
trigger: TX falling at 0s
```

</details>

- 'H' は 0x48 = 0100 1000。下位から送るので、スタートの 0 の後に 0・0・0・1・0・0・1・0、最後にストップの 1
- 4 字の間は 2 ms で、1 ms/div では 1 字が 6 px ほどの細い塊になる。字の間は CLK の周期で数え、ビットは図1 の目盛で読む

## 見るべき値

| 測る所 | 見るべき値 | 分かること |
| --- | --- | --- |
| 1 ビットの長さ (図1 の ΔX) | 8.68 µs (計算値 8.681 µs) | PIO が 115 200 bps を刻む |
| Protocol で読む字 | `Hi` の行が 0.5 s ごと (PC のシミュレーションの値) | 何を送るかは Verilog が決める |
| 字の始まりの間 | 2.000 ms (Soft-FPGA の 2 クロック。設計値) | 字を渡す速さは Soft-FPGA のクロックで決まる |
| CLK の周期 | 1.000 ms (設計値) | Soft-FPGA は 1 kHz のまま。7-1 の 13 µs よりずっと遅くてよい |
| CLK の立ち上がりから字の始まりまでの遅れ | (測って書く) µs | `eval()` と箱に入れるまでの時間 |
| 1 ビットの長さの実測 | (測って書く) µs | 水晶のずれ (5-12) の分だけ計算値からずれる |

7-17 では Soft-FPGA だけでビットを刻んで、何 bps まで出るかを測る。この題の分け方なら、bps は PIO が決め、Soft-FPGA の速さは字の数 (1 秒に何字か) にだけ効く。

## シミュレーションでの確かめ (対象外を含む)

3 つに分けて確かめた。どれも手元の道具で、実機ではない。

1. Verilog と主ループ: 手元の Verilator 5.042 で `hello_pio.v` (`-GCLK_HZ=1000`) を C++ にし、本文の `uart520.cpp` を替え玉の GPIO とタイマ (`sim/pcstub/`) と、PIO を記録するだけの替え玉で PC で 1500 クロック回した (`sim/20-pio-uart-tx-pc.cpp`。5-5 と同じ `sed` に、PIO の 3 つの include を消す行を足した)
2. PIO: `tx8n1.pio` を `pioasm` (Pico SDK 2.2.0 のビルド) が出した 6 語の命令を、PIO のエミュレータ [rp2040-pio-emulator](https://pypi.org/project/rp2040-pio-emulator/) 0.88.0 で回し、線を 8N1 として読み下した (`sim/20-pio-uart-tx-pio.py`)
3. ビルド: 本文の Docker イメージ (`sfa-dev:local` の Verilator 5.048、`wb-pico-sdk` の Pico SDK 2.2.0、`arm-none-eabi-gcc` 13.2.1)

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`hello_pio.v`、`-Wall`) | 警告なし | 警告なし | 合った |
| 字を渡す時刻 | 0.5 s ごとに 4 字、2 クロックおき | 立ち上がり 501・503・505・507 回目に 0x48・0x69・0x0D・0x0A、1001〜1007 回目に同じ 4 字 | 合った |
| 分周の値 | 150 MHz ÷ (8 × 115 200) | `sm_config_set_clkdiv` に 162.760 が渡る | 合った |
| 送りの箱 | 8 段 (`PIO_FIFO_JOIN_TX`) | 渡った | 合った |
| PIO の命令 | 6 語 | `pioasm` の出力が 6 語 (0x80a0 0xe027 0xe700 0x6601 0x0043 0xe701) | 合った |
| PIO の線を 8N1 で読む | `H` `i` CR LF | 0x48・0x69・0x0D・0x0A | 合った |
| 'H' の線の長さ (サイクル) | 1 ビット 8 サイクル | 0 が 32 (スタートと 3 ビット)・1 が 8・0 が 16・1 が 8・0 が 8・ストップの 1 が 10 | 合った |
| 分周の丸めと bps | 162 + 195/256、115 199 bps | SDK 2.2.0 の丸め (最寄りの 1/256) を真似た計算で同じ | 合った |
| `.uf2` の大きさ | 95 744 バイト、text 51 576・bss 2 468 バイト | 同じ | 合った |

### エミュレータ (picoemu) での確かめ (対象外)

picoemu (版は [5-2](02-counter-led.md#エミュレータ-picoemu-での確かめ)) に `uart520.uf2` を載せると、GP17 に PIO の出力の変化は記録されたが、1 ビットが約 17 µs (計算値の約 2 倍) で、最初の 'H' の枠が読めなかった。
picoemu の PIO のモデルの時間と分周が実機と合っていないと見て、PIO の並びは上の rp2040-pio-emulator の結果で確かめたことにし、picoemu の結果は使わなかった (確かめていない見立て)。

確かめられなかったもの。

- 実機の GP17 の波形、CLK から字までの遅れ、AD3 の Protocol で読んだ字 (実機)

## 出典

自作。`hello_pio.v` は 7-1 の `hello_top` を元にした。PIO の命令と `pioasm`・`pico_generate_pio_header` は [RP2350 Datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf) の PIO の章と Raspberry Pi の Pico SDK の `hardware_pio`。
PIO で UART を送る考えは [pico-examples](https://github.com/raspberrypi/pico-examples) の `pio/uart_tx` にもある (命令の並びはこの本で書いた)。

参考: [Raspberry Pi Pico SDK (GitHub)](https://github.com/raspberrypi/pico-sdk)
