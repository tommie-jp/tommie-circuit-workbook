---
book: fpga
chapter: 6
id: 6-15
title: 文字の LCD を初期化する手順
tier: 200
source: 自作
board: BB
device: PICO
hwtest: 2026-12-17
---

# 6-15 文字の LCD を初期化する手順

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は PC のシミュレーションで確かめ、Pico 2 のプログラムは `.uf2` までのビルドを確かめた。
> Pico 2 への書き込み、LCD の表示、AD3 での測定はしていない。「見るべき値」はシミュレーションの値で、測った値ではない。

16 文字 × 2 行の文字の LCD の多くは、日立の HD44780 か、その互換の制御 IC で動く。
文字を出すには、電源を入れた後に **決まった順と決まった待ち時間で命令を送る** 初期化が要る。
この題では、その手順を 6-12 の ROM の表に書き、表を 1 行ずつ進める状態機械で送る。手順を変えるときは表を書き換えるだけで済む。

信号は 6 本で済ませる (4 ビットの接続)。

| 信号 | 意味 |
| --- | --- |
| RS | 0 なら命令、1 なら字 |
| E | 1 から 0 に下がる所で、LCD が RS と D7〜D4 を取り込む |
| D7〜D4 | 1 語 (8 ビット) を上の 4 ビット・下の 4 ビットの 2 回に分けて送る |
| RW | GND につなぎ、書くだけにする。LCD から読まない (忙しいかを読む代わりに、決めた時間だけ待つ) |

## 手順と待ち時間

[HD44780U のデータシート](https://www.sparkfun.com/datasheets/LCD/HD44780.pdf) の「4 ビットの接続で初期化する」手順に従う。電源電圧 3.3 V の行 (2.7 V から) の値を使う。

| 何番目 | RS | 送る 4 ビット | 意味 | 資料の待ち | この題の待ち |
| --- | --- | --- | --- | --- | --- |
| (電源) | — | — | 電源を入れて LCD が動き出すまで | 40 ms 以上 | 50 ms |
| 1 | 0 | 3 | 8 ビットの接続にする (1 回目) | 4.1 ms 以上 | 5 ms |
| 2 | 0 | 3 | 同 (2 回目) | 100 µs 以上 | 1 ms |
| 3 | 0 | 3 | 同 (3 回目) | 37 µs 以上 | 1 ms |
| 4 | 0 | 2 | 4 ビットの接続にする | 37 µs 以上 | 1 ms |
| 5・6 | 0 | 2・8 | 0x28: 4 ビット・2 行・5 × 8 ドット | 37 µs 以上 | 1 ms |
| 7・8 | 0 | 0・8 | 0x08: 表示を消す | 37 µs 以上 | 1 ms |
| 9・10 | 0 | 0・1 | 0x01: 画面を消す | 表に無い (仮定: 1.52 ms) | 5 ms |
| 11・12 | 0 | 0・6 | 0x06: 書いたら右へ進む | 37 µs 以上 | 1 ms |
| 13・14 | 0 | 0・C | 0x0C: 表示を点ける (カーソルなし) | 37 µs 以上 | 1 ms |
| 15〜24 | 1 | 4・8 / 4・5 / 4・C / 4・C / 4・F | `HELLO` の 5 字 | 43 µs 以上 | 1 ms |

- 初めの 3 回の `3` は、LCD が 8 ビットと 4 ビットのどちらの接続で起きていても、まず 8 ビットにそろえるための物。電源を入れた直後の LCD は 8 ビットの接続なので、`3` と `2` は 4 本の線だけで 1 語になる
- 画面を消す (0x01) の時間は、資料の表では空欄になっている。隣の Return Home の 1.52 ms を目安と置き (仮定)、5 ms 待つ
- 資料の時間は内部の発振が 270 kHz のときの値で、電源が低いと発振が遅くなりうる。この題は 1 kHz のクロックなので、どの待ちも資料の数倍以上取れる。E の幅 (3.3 V で 450 ns 以上) も 1 ms ある

## Verilog

`sim/15-lcd-init.v` の中身。ROM の 1 語は {RS, 送る 4 ビット, 送った後に待つ ms}。

```verilog
// 文字の LCD (HD44780 互換) を 4 ビットの接続で初期化し、HELLO を書く。
// 手順は ROM の表 (6-12)。1 語 = {RS, 送る 4 ビット, 送った後に待つ ms}。クロックは 1 kHz
module lcd_init #(
    parameter POWER_MS = 50            // 電源を入れてから最初に送るまで (資料は 40 ms 以上)
) (
    input            clk,              // 1 kHz (5-7 で固定)
    input            rst,
    output reg       rs,               // 0 = 命令、1 = 字
    output reg       e,                // 立ち下がりで LCD が取り込む
    output reg [3:0] d,                // D7〜D4
    output           done
);
    localparam N = 24;                 // 手順の数
    reg [10:0] rom [0:N-1];
    initial begin
        //           RS  4 ビット  待つ ms
        rom[ 0] = {1'b0, 4'h3, 6'd5};  // 8 ビットの接続にする (1 回目)。4.1 ms 以上待つ
        rom[ 1] = {1'b0, 4'h3, 6'd1};  // 同 (2 回目)。100 µs 以上
        rom[ 2] = {1'b0, 4'h3, 6'd1};  // 同 (3 回目)
        rom[ 3] = {1'b0, 4'h2, 6'd1};  // 4 ビットの接続にする
        rom[ 4] = {1'b0, 4'h2, 6'd1};  // 0x28: 4 ビット・2 行・5x8 ドット
        rom[ 5] = {1'b0, 4'h8, 6'd1};
        rom[ 6] = {1'b0, 4'h0, 6'd1};  // 0x08: 表示を消す
        rom[ 7] = {1'b0, 4'h8, 6'd1};
        rom[ 8] = {1'b0, 4'h0, 6'd1};  // 0x01: 画面を消す。1.52 ms 以上待つ
        rom[ 9] = {1'b0, 4'h1, 6'd5};
        rom[10] = {1'b0, 4'h0, 6'd1};  // 0x06: 書いたら右へ進む
        rom[11] = {1'b0, 4'h6, 6'd1};
        rom[12] = {1'b0, 4'h0, 6'd1};  // 0x0C: 表示を点ける (カーソルなし)
        rom[13] = {1'b0, 4'hC, 6'd1};
        rom[14] = {1'b1, 4'h4, 6'd1};  // 'H' = 0x48
        rom[15] = {1'b1, 4'h8, 6'd1};
        rom[16] = {1'b1, 4'h4, 6'd1};  // 'E' = 0x45
        rom[17] = {1'b1, 4'h5, 6'd1};
        rom[18] = {1'b1, 4'h4, 6'd1};  // 'L' = 0x4C
        rom[19] = {1'b1, 4'hC, 6'd1};
        rom[20] = {1'b1, 4'h4, 6'd1};  // 'L'
        rom[21] = {1'b1, 4'hC, 6'd1};
        rom[22] = {1'b1, 4'h4, 6'd1};  // 'O' = 0x4F
        rom[23] = {1'b1, 4'hF, 6'd1};
    end

    localparam [2:0] POWER = 3'd0,     // 電源を入れた直後の待ち
                     SETUP = 3'd1,     // RS と D を出す (E = 0)
                     PULSE = 3'd2,     // E = 1
                     HOLD  = 3'd3,     // E = 0 にして待つ
                     DONE  = 3'd4;
    reg [2:0]  st;
    reg [4:0]  step;
    reg [5:0]  wait_ms;
    reg [5:0]  t;
    wire [10:0] w = rom[step];

    always @(posedge clk)
        if (rst) begin
            st <= POWER; step <= 5'd0; t <= 6'd0; wait_ms <= 6'd0;
            rs <= 1'b0; e <= 1'b0; d <= 4'h0;
        end else
            case (st)
                POWER: if (t == POWER_MS - 1) begin t <= 6'd0; st <= SETUP; end
                       else t <= t + 6'd1;
                SETUP: begin rs <= w[10]; d <= w[9:6]; wait_ms <= w[5:0]; st <= PULSE; end
                PULSE: begin e <= 1'b1; st <= HOLD; t <= 6'd0; end
                HOLD:  begin
                           e <= 1'b0;
                           if (t == wait_ms) begin
                               t <= 6'd0;
                               if (step == N - 1) st <= DONE;
                               else begin step <= step + 5'd1; st <= SETUP; end
                           end else t <= t + 6'd1;
                       end
                default: ;                     // DONE: 止まる
            endcase

    assign done = (st == DONE);
endmodule
```

- 状態は POWER (電源の後の 50 ms) → SETUP (RS と D を出す) → PULSE (E = 1) → HOLD (E = 0 にして待つ) を、表の 24 行について順に繰り返し、DONE で止まる
- D は SETUP で出し、E が 1 の間と下がった後も変えない。LCD は E の立ち下がりで取り込むので、その前後で D が落ち着いている (資料のセットアップ 60〜195 ns・ホールド 10〜20 ns を 1 ms 単位で満たす)
- 1 語に 4 クロック (待ち 1 ms のとき)。24 行で約 100 ms、電源の 50 ms と合わせて約 150 ms で終わる

Verilator の lint は警告なしで通る (`verilator --lint-only -Wall lcd_init.v`、確かめた)。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/06-state-machines/circuit/15-lcd-init.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 GP16-GP21 で LCD に 4 ビットで送り、GP2-GP7 に写しを出す
parts:
  U1: pico2 14,6 mirror
  LCD:
    type: device
    at: 6.5,7.4
    label: LCD
    turn: mirror
    pins: [D7, D6, D5, D4, E, RS, V0, VDD, RW, VSS]
  D7: port 9.5,5.53
  D6: port 9.5,5.95
  D5: port 9.5,6.37
  D4: port 9.5,6.78
  E: port 9.5,7.2
  RS: port 9.5,7.62
  V0: port 9.5,8.03
  3V3: port 9.5,8.45
  G0: ground 9.5,9.6
  D7: port 11.5,7.4
  D6: port 11.5,7.8
  D5: port 11.5,8.2
  D4: port 11.5,8.6
  E: port 11.5,9.4
  RS: port 11.5,9.8
  3V3: port 11.5,3.8
  G1: ground 10.5,3.4
  VR1: potentiometer 2,5 4,5
  3V3: port 1,5
  G2: ground 5,5.6
  V0: port 3,3.4
  M0: port 16.5,3.4
  M1: port 16.5,3.8
  M2: port 16.5,4.2
  M3: port 16.5,4.6
  M4: port 16.5,5.4
  M5: port 16.5,5.8
  AD:
    type: device
    at: 22.5,5
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, GND]
  M0: port 20.5,3.75
  M1: port 20.5,4.17
  M2: port 20.5,4.58
  M3: port 20.5,5
  M4: port 20.5,5.42
  M5: port 20.5,5.83
  G3: ground 20.5,6.8
wires:
  - LCD.D7 |- 9.5,5.53
  - LCD.D6 |- 9.5,5.95
  - LCD.D5 |- 9.5,6.37
  - LCD.D4 |- 9.5,6.78
  - LCD.E |- 9.5,7.2
  - LCD.RS |- 9.5,7.62
  - LCD.V0 |- 9.5,8.03
  - LCD.VDD |- 9.5,8.45
  - LCD.RW |- 9.5,8.87
  - LCD.VSS |- 9.5,9.28 -- 9.5,9.6
  - 9.5,8.87 -- 9.5,9.28
  - U1.GP21 |- 11.5,7.4
  - U1.GP20 |- 11.5,7.8
  - U1.GP19 |- 11.5,8.2
  - U1.GP18 |- 11.5,8.6
  - U1.GP17 |- 11.5,9.4
  - U1.GP16 |- 11.5,9.8
  - U1.3V3 |- 11.5,3.8
  - U1.GND38 |- 10.5,3 -- 10.5,3.4
  - 1,5 -- 2,5
  - 4,5 -- 5,5 -- 5,5.6
  - VR1.w -- 3,3.4
  - U1.GP2 |- 16.5,3.4
  - U1.GP3 |- 16.5,3.8
  - U1.GP4 |- 16.5,4.2
  - U1.GP5 |- 16.5,4.6
  - U1.GP6 |- 16.5,5.4
  - U1.GP7 |- 16.5,5.8
  - AD.DIO0 |- 20.5,3.75
  - AD.DIO1 |- 20.5,4.17
  - AD.DIO2 |- 20.5,4.58
  - AD.DIO3 |- 20.5,5
  - AD.DIO4 |- 20.5,5.42
  - AD.DIO5 |- 20.5,5.83
  - AD.GND |- 20.5,6.25 -- 20.5,6.8
style:
  pitch: 1.2
  grid: on
```

</details>

- 線で結ぶ代わりに、同じ名前の端子どうしがつながっている
- LCD は 16 ピンのモジュールで、使うのは VSS・VDD・V0・RS・RW・E・D4〜D7 の 10 本。D0〜D3 とバックライト (A・K) はつながない
- V0 は文字の濃さ (コントラスト)。VR1 (10 kΩ) で 0〜3.3 V の間の電圧を作って入れ、字が見えるように回す
- GP2〜GP7 の M0〜M5 は RS・E・D4〜D7 の **写し**。プログラムが同じ値を同じ時に出す。LCD の線と AD3 の線が同じ列の穴に集まらないよう、測る線を別のピンに分けた

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | Soft-FPGA を動かす。USB から給電 |
| LCD | 16 文字 × 2 行の文字 LCD (HD44780 互換、**3.3 V で動く物**、16 ピン) | 1 | 字を出す |
| VR1 | 半固定抵抗 10 kΩ (B10K) | 1 | 文字の濃さ |
| — | ブレッドボード (full、63 列) | 1 | |
| — | ジャンパ線 (オス-メス 10 本、オス-オス 約 10 本) | | LCD の 16 ピンのヘッダにつなぐ |
| AD | Analog Discovery 3 | 1 | Logic で 6 本を測る |

電源は 3.3 V (Pico 2 の 3V3)。教科書の既定の 5 V から外すのは、Pico 2 のピンに 5 V を入れると壊れるため (0-3)。
HD44780U は 2.7〜5.5 V で動くが、液晶の駆動に 5 V が要るモジュールもある。買うときに 3.3 V で動くと書いてある物を選ぶ (仮定。型番は決めていない)。
5 V のモジュールを使うなら、RW を GND にしているので Pico 2 は出すだけになるが、LCD が 3.3 V の H を H と読むかは資料で確かめる。
LCD の部品は tommie-fence に無いので、基板の外の機器 (`type: device`) で描いた。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/06-state-machines/breadboard/15-lcd-init.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 LCD は上の列 (a 行)、AD3 の Logic は下の列 (j 行) に挿す
board: full
parts:
  MCU: pico2 @ h5
  VR1: potentiometer d40(1) d41(W) d42(3) 10k
  LCD:
    type: device
    at: top
    label: 文字の LCD (16x2)
    pins: [D7, D6, D5, D4, E, RS, VSS, VDD, RW, V0]
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [GND, DIO0, DIO1, DIO2, DIO3, DIO4, DIO5]
wires:
  - a7 -- -t7 black
  - a9 -- +t9 red
  - a40 -- +t40 red
  - a42 -- -t42 black
  - -t63 -- -b63 black
  - LCD.D7 -- a18 yellow
  - LCD.D6 -- a19 yellow
  - LCD.D5 -- a20 yellow
  - LCD.D4 -- a21 yellow
  - LCD.E -- a23 blue
  - LCD.RS -- a24 white
  - LCD.VSS -- -t30 black
  - LCD.VDD -- +t32 red
  - LCD.RW -- -t34 black
  - LCD.V0 -- a41 orange
  - j12 -- -b12 black
  - AD.GND -- -b6 black
  - AD.DIO0 -- j8 green
  - AD.DIO1 -- j9 green
  - AD.DIO2 -- j10 green
  - AD.DIO3 -- j11 green
  - AD.DIO4 -- j13 green
  - AD.DIO5 -- j14 green
```

</details>

- Pico 2 は USB を左に向けて `@ h5` に挿す (6-2 と同じ)。上の列 (c 行) の 21・22 番 (GP16・GP17) は 24・23 列、24〜27 番 (GP18〜GP21) は 21〜18 列、36 番 3V3 は 9 列、38 番 GND は 7 列
- 3V3 を上の + レール (赤) へ、GND を上の − レール (黒) へ配る。LCD の VDD は + レール、VSS と RW は − レール
- VR1 は 40〜42 列の d 行。両端を + と − のレールへ、真ん中 (W) から LCD の V0 へ (橙)
- AD3 は下の列 (h 行) の 4〜7 番 (GP2〜GP5、8〜11 列) と 9・10 番 (GP6・GP7、13・14 列) の j 行に挿す。下の − レールは 8 番 GND (12 列) から取り、右端 (63 列) で上の − レールとつなぐ
- LCD の線そのものを測りたいときは、AD3 の DIO0〜DIO5 を、LCD の線の列の b 行に挿し替える

## Pico 2 のプログラム

組み方は 6-18 と同じ (5-3・5-7)。入力は無く、出力だけ。

| Verilog | Pico 2 | 向き | 設定 |
| --- | --- | --- | --- |
| `clk` | (ピンなし) | — | 500 µs ごとのタイマ割り込みで 0 と 1 を交互に入れて評価する (5-7)。1 kHz |
| `rst` | (ピンなし) | — | 起動して最初の 2 クロックだけ 1 |
| `rs` `e` `d[3:0]` | GP16・GP17・GP18〜GP21 | 出力 | LCD へ |
| 同じ 6 本の写し | GP2〜GP7 | 出力 | Logic で読む |
| `done` | GP25 | 出力 | Pico 2 の基板の LED |

`lcd_pico.cpp`:

```cpp
// 6-15 文字の LCD の初期化 — 5-7 の繰り返しタイマで 1 kHz に固定して lcd_init を回す
#include "pico/stdlib.h"
#include "Vlcd_init.h"

constexpr uint PIN_RS   = 16;      // GP16: RS
constexpr uint PIN_E    = 17;      // GP17: E
constexpr uint PIN_D4   = 18;      // GP18〜GP21: D4〜D7
constexpr uint PIN_MON0 = 2;       // GP2〜GP7: RS・E・D4〜D7 の写し (Logic で見る)
constexpr uint PIN_DONE = 25;      // GP25: Pico 2 の基板の LED。初期化と字を書き終えたら点く
constexpr int64_t HALF_US = 500;   // 半周期 500 µs → クロック 1 kHz

static VerilatedContext ctx;
static Vlcd_init top{&ctx};
static unsigned g_clk = 0;

static void put_pins() {
    const unsigned v = top.rs | (top.e << 1) | (top.d << 2);   // RS, E, D4〜D7 の 6 ビット
    gpio_put(PIN_RS, top.rs);
    gpio_put(PIN_E, top.e);
    for (uint i = 0; i < 4; i++) gpio_put(PIN_D4 + i, (top.d >> i) & 1u);
    for (uint i = 0; i < 6; i++) gpio_put(PIN_MON0 + i, (v >> i) & 1u);
    gpio_put(PIN_DONE, top.done);
}

static bool on_half(repeating_timer_t*) {
    g_clk ^= 1u;
    top.clk = g_clk;
    top.eval();
    put_pins();
    return true;                                // 次も呼ぶ
}

int main() {
    for (uint p : {PIN_RS, PIN_E, PIN_D4, PIN_D4 + 1, PIN_D4 + 2, PIN_D4 + 3, PIN_DONE}) {
        gpio_init(p);
        gpio_set_dir(p, GPIO_OUT);
    }
    for (uint i = 0; i < 6; i++) {
        gpio_init(PIN_MON0 + i);
        gpio_set_dir(PIN_MON0 + i, GPIO_OUT);
    }

    // リセットを 2 クロック掛ける (E は 0 のまま)
    top.rst = 1;
    for (int i = 0; i < 2; i++) {
        top.clk = 0; top.eval();
        top.clk = 1; top.eval();
    }
    top.rst = 0;
    put_pins();

    repeating_timer_t timer;
    add_repeating_timer_us(-HALF_US, on_half, nullptr, &timer);   // 負の周期: 呼び始めの間隔 (5-7)
    while (true) tight_loop_contents();
}
```

ビルドは 6-18 と同じ手順で、`CMakeLists.txt` の最後の行と `verilate.sh` を次に替える。

```cmake
add_soft_fpga(lcd_pico lcd_pico.cpp lcd_init)
```

`verilate.sh`:

```bash
#!/bin/sh
# Verilog を C++ にする (sfa-dev のコンテナの中で打つ)
set -e
rm -rf vlinc && cp -r /usr/local/share/verilator/include vlinc
verilator --cc --no-timing --no-trace -Wall --prefix Vlcd_init --top-module lcd_init --Mdir v_lcd_init \
  lcd_init.v
```

空のフォルダから作ってビルドし、`build/lcd_pico.uf2` (94 720 バイト) ができた。`lcd_pico.cpp` に警告は出なかった。**実機では動かしていない。**

## 動かす — PC のシミュレーション

試験 `sim/15-lcd-init-tb.v` は、HD44780 の取り込み方を真似たモデルをつなぐ。E の立ち下がりで D7〜D4 を取り込み、`2` を受けるまでは 1 回で 1 語、受けた後は 2 回で 1 語にまとめる。
同時に、上の表の「資料の待ち」と E の幅 (450 ns)、E が 1 の間に RS と D が変わらないことを数える。

```bash
# WSL2 の bash
iverilog -g2012 -o tb sim/15-lcd-init.v sim/15-lcd-init-tb.v && vvp -n tb
```

```text
    53.000 ms  8-bit  RS=0 0x30
    61.000 ms  8-bit  RS=0 0x30
    65.000 ms  8-bit  RS=0 0x30
    69.000 ms  8-bit  RS=0 0x20
    77.000 ms  4-bit  RS=0 0x28
    85.000 ms  4-bit  RS=0 0x08
    93.000 ms  4-bit  RS=0 0x01
   105.000 ms  4-bit  RS=0 0x06
   113.000 ms  4-bit  RS=0 0x0c
   121.000 ms  4-bit  RS=1 0x48
   129.000 ms  4-bit  RS=1 0x45
   137.000 ms  4-bit  RS=1 0x4c
   145.000 ms  4-bit  RS=1 0x4c
   153.000 ms  4-bit  RS=1 0x4f
done at 154.000 ms
E pulses 24, commands 9, chars 5, display  on, line 1 "HELLO           "
timing violations 0, smallest margin 2900.0 us
```

- 時刻は E の立ち下がり (0 ms の数え方は図3 と同じ)。初めの 4 つは 8 ビットの接続として 1 回で受け、0x20 で 4 ビットに切り替わる
- 命令は 9 語 (8 ビットの 4 つと 4 ビットの 5 つ)、字は 5 語で、1 行目に `HELLO` が入り、表示は点いた
- 資料の待ちを破った所は 0。一番余裕が小さいのは 2.9 ms で、どの待ちも資料の時間より 2.9 ms 以上長い

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0 (RS)・DIO1 (E)・DIO2〜DIO5 (D4〜D7) を Enable。DIO は 3.3 V。GND を共通にする (0-4) |
| バス | DIO5〜DIO2 を 1 本のバス (16 進) にする |
| 時間軸 | 12 ms/div (10 目盛で 120 ms)。画面の左端を 40 ms (トリガの 12 ms 前) に。標本化 100 kS/s (120 ms で 1 万 2000 標本) |
| トリガ | DIO1 (E) の最初の立ち上がり。Pico 2 の RUN を GND に落として離す (か USB を挿し直す) と、初めからやり直す |

一番速い変化は E の 1 ms で、100 kS/s はその 100 倍。1 目盛を 20 ms にすると E の 1 ms が画面の 3 px になり、線に見えない。

## Logic に見えるはずの画面

`sim/15-lcd-init-wave-tb.v` で、リセットを解いてから 160 ms を書き出し、40〜160 ms を写した。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/06-state-machines/logic/15-lcd-init.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図3 50 ms 待ってから 3・3・3・2 を送り、命令 5 つと字 5 つを 4 ビットずつ送る
device: ad3
time: 12ms/div
start: 40ms
sample: 100kHz
signals:
  RS: dio0 edges 0s=0 115ms=1
  E: dio1 edges 0s=0 52ms=1 53ms=0 60ms=1 61ms=0 64ms=1 65ms=0 68ms=1 69ms=0 72ms=1 73ms=0 76ms=1 77ms=0 80ms=1 81ms=0 84ms=1 85ms=0 88ms=1 89ms=0 92ms=1 93ms=0 100ms=1 101ms=0 104ms=1 105ms=0 108ms=1 109ms=0 112ms=1 113ms=0 116ms=1 117ms=0 120ms=1 121ms=0 124ms=1 125ms=0 128ms=1 129ms=0 132ms=1 133ms=0 136ms=1 137ms=0 140ms=1 141ms=0 144ms=1 145ms=0 148ms=1 149ms=0 152ms=1 153ms=0
  D4: dio2 edges 0s=0 51ms=1 67ms=0 91ms=1 99ms=0 127ms=1 131ms=0 151ms=1
  D5: dio3 edges 0s=0 51ms=1 75ms=0 103ms=1 107ms=0 151ms=1
  D6: dio4 edges 0s=0 103ms=1 107ms=0 111ms=1 119ms=0 123ms=1
  D7: dio5 edges 0s=0 75ms=1 79ms=0 83ms=1 87ms=0 111ms=1 115ms=0 119ms=1 123ms=0 135ms=1 139ms=0 143ms=1 147ms=0 151ms=1
buses:
  Data: D7 D6 D5 D4 hex
cursors: [53ms, 61ms]
trigger: E rising at 52ms
```

</details>

- 52 ms までは電源の後の待ちで、何も送らない
- X1 (53 ms) は 1 回目の `3` の E の立ち下がり、X2 (61 ms) は 2 回目。ΔX = 8 ms が「4.1 ms 以上」の待ち (待ち 5 ms と SETUP・PULSE の 2 クロック、E の 1 ms)
- 115 ms に RS が 1 になり、そこから先が `HELLO` の 10 回 (`4` `8` `4` `5` `4` `C` `4` `C` `4` `F`)
- 画面を消す命令の後 (93 ms → 次は 101 ms) だけ間が長い

## 見るべき値

シミュレーションの値。実機では測っていない。実機では Logic で E の時刻を読み、LCD に `HELLO` が出るかを見て、表に書き加える。

| 見る所 | シミュレーション | 実機 (測って書く) |
| --- | --- | --- |
| 最初の E (電源の後の待ち) | 52 ms に立ち上がる (資料: 40 ms 以上) | |
| 1 回目と 2 回目の `3` の間 (図3 の ΔX) | 8 ms (資料: 4.1 ms 以上) | |
| E の幅 | 1 ms (資料: 450 ns 以上) | |
| 字を書き終える時刻 (`done`) | 154 ms | |
| 資料の待ちの破れ | 0 (一番小さい余裕 2.9 ms) | |
| LCD の表示 | 1 行目に `HELLO` (モデル) | |
| Tang Nano 9K 向けの大きさ (`synth_gowin`) | FF 24・LUT 102 | |

## シミュレーションでの確かめ (対象外を含む)

本文の `lcd_init` は `sim/15-lcd-init.v` の写しで、試験は `sim/15-lcd-init-tb.v`、図3 は `sim/15-lcd-init-wave-tb.v` の出力から写した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`verilator --lint-only -Wall`) | 警告なし | 0 件 | 合った |
| 試験 (Icarus Verilog 12.0) | 本文の 17 行 | 同じ 17 行 | 合った |
| 同じ試験 (Verilator 5.042、`--binary --timing`) | `HELLO`、破れ 0、余裕 2.9 ms | 同じ | 合った |
| 図3 の 160 ms | レーンとバスの値 | 全クロックで同じ (`done` は 154 ms に 1) | 合った |
| 大きさ (`yosys -p "read_verilog 15-lcd-init.v; synth_gowin -top lcd_init; stat"`) | FF 24・LUT 102 | DFF 5・DFFRE 19、LUT1 61・LUT2 22・LUT3 4・LUT4 15 (ほかに ALU 11・MUX2_LUT5〜7 75) | 合った |
| `.uf2` のビルド (`sfa-dev:local` の Verilator 5.048、`wb-pico-sdk` の Pico SDK 2.2.0) | 94 720 バイト | 94 720 バイト。`.cpp` の警告 0 件 | 合った |

確かめられなかったもの。

- Pico 2 への書き込み、実物の LCD の表示と文字の濃さ、AD3 での測定
- 3.3 V で動く LCD の型番 (決めていない)。互換の IC で手順の時間が違う物があるかも確かめていない
- LCD のモデルは取り込み方と待ち時間だけを真似た物で、文字の形や表示の中身は真似ていない
- picoemu (5-2) での確かめ。この題では回していない

## 出典

自作。初期化の手順と待ち時間は日立の [HD44780U のデータシート](https://www.sparkfun.com/datasheets/LCD/HD44780.pdf) (「Initializing by Instruction」の 4 ビットの接続の図と、命令の表)。
手順を ROM の表にする形は 6-12、クロックの固定は 5-7、Pico 2 のビルドは 5-1 と 6-18。
参考: [Hitachi HD44780 LCD controller (Wikipedia、英語)](https://en.wikipedia.org/wiki/Hitachi_HD44780_LCD_controller)
