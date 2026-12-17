---
book: fpga
chapter: 6
id: 6-14
title: キーパッドの走査
tier: 200
source: 自作
board: BB
device: PICO
hwtest: 2026-12-17
---

# 6-14 キーパッドの走査

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は PC のシミュレーションで確かめ、Pico 2 のプログラムは `.uf2` までのビルドを確かめた。
> Pico 2 への書き込み、キーパッドを押す試し、AD3 での測定はしていない。「見るべき値」はシミュレーションの値で、測った値ではない。

電卓や電話のような 16 個のキーを、1 つずつ線で読むと 16 本のピンが要る。
キーパッドは、キーを 4 行 × 4 列の格子の交点に置き、行の線 4 本と列の線 4 本の計 8 本で 16 個を読む。
キーを押すと、その行の線と列の線がつながる。

読み方は **走査** (スキャン) である。行を 1 本ずつ順に L に引き、そのとき L になった列を見る。
R1 を L にしたとき C1 が L なら、押されているのは R1 と C1 の交点のキーである。
この題では走査を状態機械にし、6-3 のチャタリング取りと同じ考え (同じ値が続いたら採る) で、押した・離したを決める。

| キーの番号 (行 × 4 + 列) | C0 | C1 | C2 | C3 |
| --- | --- | --- | --- | --- |
| R0 | 0 (`1`) | 1 (`2`) | 2 (`3`) | 3 (`A`) |
| R1 | 4 (`4`) | 5 (`5`) | 6 (`6`) | 7 (`B`) |
| R2 | 8 (`7`) | 9 (`8`) | 10 (`9`) | 11 (`C`) |
| R3 | 12 (`*`) | 13 (`0`) | 14 (`#`) | 15 (`D`) |

括弧の中は、よく売られている 4 × 4 のメンブレンキーパッドの印字の例。行と列の線の並びは品物で違うので、買った物の資料かテスタで確かめる (仮定)。

## 決めたこと

- クロックは 5-7 の方法で **1 kHz**。1 クロックに 1 行ずつ進むので、4 行の走査 1 回が 4 ms
- 列は Pico 2 の中でプルアップする。押していない列は H、L にした行の上で押されたキーの列だけ L
- 行は「L に引く」か「放す」かの 2 つにする。H を出さないのは、同じ列の 2 つのキーを同時に押したとき、H の行と L の行がキーを通してつながり、ピンどうしがぶつかるから。Pico 2 では、L に引く行だけ出力 (値は 0) にし、ほかは入力に戻す
- **同じ結果が 5 回の走査 (20 ms) 続いたら** 押したと認め、`valid` を 1 クロック出す。離したのも 5 回続いたら認める。キーの跳ね (数 ms。6-3) はこれで取れる
- 1 回の走査で 2 つ以上のキーが押されていたら、番号の小さいほうを採る。3 つ押すと押していないキーまで押されたように見えること (ゴースト) があり、防ぐには各キーにダイオードを入れる。この題では扱わない

## Verilog

`sim/14-keypad-scan.v` の中身。

```verilog
// 4 x 4 のキーパッドを走査する。1 クロック (1 ms) に 1 行ずつ L にし、列を読む。
// 同じキーが 5 回の走査 (20 ms) 続いたら押したと認め、離したのも 5 回続いたら認める
module keypad_scan #(
    parameter STABLE = 5               // 何回続いたら認めるか (1 回の走査 = 4 クロック)
) (
    input            clk,              // 1 kHz (5-7 で固定)
    input            rst,
    input      [3:0] col_n,            // 列 C0〜C3。押したキーの列だけ L (Pico 2 の中でプルアップ)
    output     [3:0] row_n,            // 行 R0〜R3。0 = L に引く、1 = 放す (ハイインピーダンス)
    output reg [3:0] code,             // 押したキーの番号 = 行 x 4 + 列
    output           pressed,          // 押している間 1
    output reg       valid             // 押したと認めたクロックだけ 1
);
    reg  [1:0] r;                      // いま L にしている行
    always @(posedge clk)
        if (rst) r <= 2'd0;
        else     r <= r + 2'd1;
    assign row_n = ~(4'b0001 << r);

    // この行で押されている列 (いちばん若い列)
    wire       any = ~&col_n;
    wire [1:0] c   = !col_n[0] ? 2'd0 : !col_n[1] ? 2'd1 : !col_n[2] ? 2'd2 : 2'd3;

    // 1 回の走査 (R0〜R3) で見つけたキー。最初に見つけた物を残す
    reg        hit;
    reg  [3:0] key;
    wire       scan_hit = hit | any;
    wire [3:0] scan_key = hit ? key : {r, c};
    always @(posedge clk)
        if (rst || r == 2'd3) begin hit <= 1'b0; key <= 4'd0; end
        else if (any && !hit) begin hit <= 1'b1; key <= {r, c}; end

    // 走査の結果が何回続いたか
    reg        last_hit;
    reg  [3:0] last_key;
    reg  [2:0] same;
    wire       repeat_now = (scan_hit == last_hit) && (!scan_hit || scan_key == last_key);
    wire [2:0] same_next  = repeat_now ? ((same == STABLE - 1) ? same : same + 3'd1) : 3'd0;
    wire       settled    = (same_next == STABLE - 1);   // この走査で STABLE 回続いた
    always @(posedge clk)
        if (rst) begin
            last_hit <= 1'b0; last_key <= 4'd0; same <= 3'd0;
        end else if (r == 2'd3) begin
            last_hit <= scan_hit; last_key <= scan_key; same <= same_next;
        end

    // 状態機械: 離している (UP) と押している (DOWN)
    localparam UP = 1'b0, DOWN = 1'b1;
    reg st;
    always @(posedge clk)
        if (rst) begin
            st <= UP; code <= 4'd0; valid <= 1'b0;
        end else begin
            valid <= 1'b0;
            if (r == 2'd3 && settled)
                case (st)
                    UP:   if (scan_hit)  begin st <= DOWN; code <= scan_key; valid <= 1'b1; end
                    DOWN: if (!scan_hit) st <= UP;
                endcase
        end
    assign pressed = (st == DOWN);
endmodule
```

- `r` は毎クロック 1 つ進む。`row_n` は `r` の行だけ 0 (L に引く)
- 列を読むのは、その行を L にしてから 1 クロック後の立ち上がり。Pico 2 の Soft-FPGA は立ち上がりの直前に列のピンを読むので、行を変えてから 1 ms 待って読むことになる。プルアップ (約 50 kΩ (キロオーム)) と配線の容量 (数十 pF と仮定) の時定数は数 µs で、1 ms には十分足りる
- 走査の結果は、R3 を読む立ち上がり (`r == 3`) でまとめる。`same` は同じ結果が何回続いたか
- 状態機械は UP (離している) と DOWN (押している) の 2 つだけ。押し続けても `valid` は 1 回しか出ない

Verilator の lint は警告なしで通る (`verilator --lint-only -Wall keypad_scan.v`、確かめた)。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/06-state-machines/circuit/14-keypad-scan.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 GP16-GP26 で走査し、GP2-GP9 に写しを、GP10-GP13 に番号を出す
parts:
  U1: pico2 9,6 mirror
  KP:
    type: device
    at: 2.5,7.8
    label: KEYS
    turn: mirror
    pins: [C3, C2, C1, C0, R3, R2, R1, R0]
  C3: port 4.5,6.55
  C2: port 4.5,6.97
  C1: port 4.5,7.38
  C0: port 4.5,7.8
  R3: port 4.5,8.22
  R2: port 4.5,8.63
  R1: port 4.5,9.05
  R0: port 4.5,9.47
  C3: port 6.5,5.8
  C2: port 6.5,6.6
  C1: port 6.5,7.4
  C0: port 6.5,7.8
  R3: port 6.5,8.2
  R2: port 6.5,8.6
  R1: port 6.5,9.4
  R0: port 6.5,9.8
  G0: ground 6.5,3.4
  M0: port 11.5,3.4
  M1: port 11.5,3.8
  M2: port 11.5,4.2
  M3: port 11.5,4.6
  M4: port 11.5,5.4
  M5: port 11.5,5.8
  M6: port 11.5,6.2
  M7: port 11.5,6.6
  K0: port 11.5,7.4
  K1: port 11.5,7.8
  K2: port 11.5,8.2
  K3: port 11.5,8.6
  AD:
    type: device
    at: 18.5,6
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, DIO8, DIO9, DIO10, DIO11, GND]
  M0: port 16.5,3.5
  M1: port 16.5,3.92
  M2: port 16.5,4.33
  M3: port 16.5,4.75
  M4: port 16.5,5.17
  M5: port 16.5,5.58
  M6: port 16.5,6
  M7: port 16.5,6.42
  K0: port 16.5,6.83
  K1: port 16.5,7.25
  K2: port 16.5,7.67
  K3: port 16.5,8.08
  G1: ground 16.5,9
wires:
  - KP.C3 |- 4.5,6.55
  - KP.C2 |- 4.5,6.97
  - KP.C1 |- 4.5,7.38
  - KP.C0 |- 4.5,7.8
  - KP.R3 |- 4.5,8.22
  - KP.R2 |- 4.5,8.63
  - KP.R1 |- 4.5,9.05
  - KP.R0 |- 4.5,9.47
  - U1.GP26 |- 6.5,5.8
  - U1.GP22 |- 6.5,6.6
  - U1.GP21 |- 6.5,7.4
  - U1.GP20 |- 6.5,7.8
  - U1.GP19 |- 6.5,8.2
  - U1.GP18 |- 6.5,8.6
  - U1.GP17 |- 6.5,9.4
  - U1.GP16 |- 6.5,9.8
  - U1.GND38 |- 6.5,3 -- 6.5,3.4
  - U1.GP2 |- 11.5,3.4
  - U1.GP3 |- 11.5,3.8
  - U1.GP4 |- 11.5,4.2
  - U1.GP5 |- 11.5,4.6
  - U1.GP6 |- 11.5,5.4
  - U1.GP7 |- 11.5,5.8
  - U1.GP8 |- 11.5,6.2
  - U1.GP9 |- 11.5,6.6
  - U1.GP10 |- 11.5,7.4
  - U1.GP11 |- 11.5,7.8
  - U1.GP12 |- 11.5,8.2
  - U1.GP13 |- 11.5,8.6
  - AD.DIO0 |- 16.5,3.5
  - AD.DIO1 |- 16.5,3.92
  - AD.DIO2 |- 16.5,4.33
  - AD.DIO3 |- 16.5,4.75
  - AD.DIO4 |- 16.5,5.17
  - AD.DIO5 |- 16.5,5.58
  - AD.DIO6 |- 16.5,6
  - AD.DIO7 |- 16.5,6.42
  - AD.DIO8 |- 16.5,6.83
  - AD.DIO9 |- 16.5,7.25
  - AD.DIO10 |- 16.5,7.67
  - AD.DIO11 |- 16.5,8.08
  - AD.GND |- 16.5,8.5 -- 16.5,9
style:
  pitch: 1.2
  grid: on
```

</details>

- 線で結ぶ代わりに、同じ名前の端子どうしがつながっている
- キーパッド (KP) は基板の外の部品として描いた。8 本の線が出たフィルムのキーパッドを、ジャンパ線でブレッドボードにつなぐ
- 行 R0〜R3 は GP16〜GP19、列 C0〜C3 は GP20・GP21・GP22・GP26 (Pico 2 の基板の上の側のピン)
- GP2〜GP9 の M0〜M7 は、行 (M0〜M3) と、読んだ列 (M4〜M7) の **写し**。プログラムが毎クロック同じ値を出す。キーパッドの線と AD3 の線が同じ列の穴に集まらないよう、測る線を別のピンに分けた
- キーの番号 K0〜K3 (`code` の 0〜3 ビット) は GP10〜GP13。押している間は Pico 2 の基板の LED (GP25) が点く
- AD3 の Logic は 12 本を読む。DIO0〜DIO3 が行の写し、DIO4〜DIO7 が列の写し、DIO8〜DIO11 がキーの番号

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | Soft-FPGA を動かす。USB から給電 |
| KP | 4 × 4 のメンブレンキーパッド (8 ピン、2.54 mm の受け口) | 1 | 16 個のキー |
| — | ブレッドボード (full、63 列) | 1 | |
| — | ジャンパ線 (オス-メス 8 本、オス-オス 1 本) | | キーパッドの受け口はメス |
| AD | Analog Discovery 3 | 1 | Logic で 12 本を測る |

電源は 3.3 V (Pico 2 の GPIO)。教科書の既定の 5 V から外すのは、Pico 2 のピンに 5 V を入れると壊れるため (0-3)。
キーパッドには電源が要らない。流れるのは、押したキーを通ってプルアップから L の行へ流れる電流だけで、3.3 V ÷ 50 kΩ ≈ 66 µA (見積り)。
キーパッドの部品は tommie-fence に無いので、基板の外の機器 (`type: device`) で描いた。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/06-state-machines/breadboard/14-keypad-scan.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 キーパッドは上の列 (a 行)、AD3 の Logic は下の列 (j 行) に挿す
board: full
parts:
  MCU: pico2 @ h5
  KP:
    type: device
    at: top
    label: キーパッド
    pins: [C3, C2, C1, C0, R3, R2, R1, R0]
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [GND, DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, DIO8, DIO9, DIO10, DIO11]
wires:
  - KP.C3 -- a14 yellow
  - KP.C2 -- a16 yellow
  - KP.C1 -- a18 yellow
  - KP.C0 -- a19 yellow
  - KP.R3 -- a20 blue
  - KP.R2 -- a21 blue
  - KP.R1 -- a23 blue
  - KP.R0 -- a24 blue
  - j12 -- -b12 black
  - AD.GND -- -b6 black
  - AD.DIO0 -- j8 green
  - AD.DIO1 -- j9 green
  - AD.DIO2 -- j10 green
  - AD.DIO3 -- j11 green
  - AD.DIO4 -- j13 green
  - AD.DIO5 -- j14 green
  - AD.DIO6 -- j15 green
  - AD.DIO7 -- j16 green
  - AD.DIO8 -- j18 purple
  - AD.DIO9 -- j19 purple
  - AD.DIO10 -- j20 purple
  - AD.DIO11 -- j21 purple
```

</details>

- Pico 2 は USB を左に向けて `@ h5` に挿す (6-2 と同じ)。上の列 (c 行) の 21・22・24・25 番 (GP16〜GP19) は 24・23・21・20 列、26・27・29・31 番 (GP20・GP21・GP22・GP26) は 19・18・16・14 列
- キーパッドの 8 本 (行は青、列は黄) は上の列の a 行に挿す
- 下の列 (h 行) の 4〜7 番 (GP2〜GP5) は 8〜11 列、9〜12 番 (GP6〜GP9) は 13〜16 列、14〜17 番 (GP10〜GP13) は 18〜21 列。AD3 の Logic (写しは緑、番号は紫) はそれぞれの j 行に挿す
- GND は 8 番 (12 列) から下の − レールへ。AD3 の GND もそこに挿す。キーパッドは GND を使わない
- キーパッドの受け口の 1〜8 番が R0〜R3・C0〜C3 の順とは限らない (上の仮定)。キーパッドの線そのものを測りたいときは、AD3 の DIO0〜DIO7 を a 行の隣の b 行に挿し替える

## Pico 2 のプログラム

組み方は 6-18 と同じ (5-3・5-7)。新しいのは、行のピンを「出力で L」と「入力 (放す)」で切り替える所である。

| Verilog | Pico 2 | 向き | 設定 |
| --- | --- | --- | --- |
| `clk` | (ピンなし) | — | 500 µs (マイクロ秒) ごとのタイマ割り込みで 0 と 1 を交互に入れて評価する (5-7)。1 kHz |
| `rst` | (ピンなし) | — | 起動して最初の 2 クロックだけ 1 |
| `row_n[3:0]` | GP16〜GP19 | 出力か入力 | 0 の行だけ出力 (L)、1 の行は入力 |
| `col_n[3:0]` | GP20・GP21・GP22・GP26 | 入力 | 中のプルアップを有効に |
| `row_n`・`col_n` の写し | GP2〜GP5・GP6〜GP9 | 出力 | Logic で読む |
| `code[3:0]` | GP10〜GP13 | 出力 | Logic で読む |
| `pressed` | GP25 | 出力 | Pico 2 の基板の LED |
| `valid` | (ピンなし) | — | 使わない |

`keypad_pico.cpp`:

```cpp
// 6-14 キーパッドの走査 — 5-7 の繰り返しタイマで 1 kHz に固定して keypad_scan を回す
#include "pico/stdlib.h"
#include "Vkeypad_scan.h"

constexpr uint PIN_ROW[4] = {16, 17, 18, 19};  // 行 R0〜R3。L に引くか、放す (入力にする)
constexpr uint PIN_COL[4] = {20, 21, 22, 26};  // 列 C0〜C3。中のプルアップ
constexpr uint PIN_MON0   = 2;       // GP2〜GP9: 行と列の写し (Logic で見る)
constexpr uint PIN_CODE0  = 10;      // GP10〜GP13: キーの番号 (4 ビット)
constexpr uint PIN_PRESSED = 25;     // GP25: Pico 2 の基板の LED
constexpr int64_t HALF_US = 500;     // 半周期 500 µs → クロック 1 kHz

static VerilatedContext ctx;
static Vkeypad_scan top{&ctx};
static unsigned g_clk = 0;

static bool on_half(repeating_timer_t*) {
    g_clk ^= 1u;
    if (g_clk) {                                // 立ち上がりの前に 1 回だけ読む
        unsigned c = 0;
        for (uint i = 0; i < 4; i++) c |= (gpio_get(PIN_COL[i]) ? 1u : 0u) << i;
        top.col_n = c;
    }
    top.clk = g_clk;
    top.eval();
    for (uint i = 0; i < 4; i++) {
        // 0 の行だけ出力 (L) にし、ほかは入力に戻して放す。2 つのキーを同時に押しても行どうしがぶつからない
        gpio_set_dir(PIN_ROW[i], ((top.row_n >> i) & 1u) ? GPIO_IN : GPIO_OUT);
        gpio_put(PIN_MON0 + i, (top.row_n >> i) & 1u);       // 行の写し
        gpio_put(PIN_MON0 + 4 + i, (top.col_n >> i) & 1u);   // 読んだ列の写し
        gpio_put(PIN_CODE0 + i, (top.code >> i) & 1u);
    }
    gpio_put(PIN_PRESSED, top.pressed);
    return true;                                // 次も呼ぶ
}

int main() {
    for (uint i = 0; i < 4; i++) {
        gpio_init(PIN_ROW[i]);
        gpio_put(PIN_ROW[i], 0);                // 出力にしたときは必ず L
        gpio_set_dir(PIN_ROW[i], GPIO_IN);
        gpio_init(PIN_COL[i]);
        gpio_set_dir(PIN_COL[i], GPIO_IN);
        gpio_pull_up(PIN_COL[i]);
    }
    for (uint p = PIN_MON0; p < PIN_CODE0 + 4; p++) {   // GP2〜GP13 は出力
        gpio_init(p);
        gpio_set_dir(p, GPIO_OUT);
    }
    gpio_init(PIN_PRESSED);
    gpio_set_dir(PIN_PRESSED, GPIO_OUT);

    // リセットを 2 クロック掛ける
    top.col_n = 0xF;
    top.rst = 1;
    for (int i = 0; i < 2; i++) {
        top.clk = 0; top.eval();
        top.clk = 1; top.eval();
    }
    top.rst = 0;

    repeating_timer_t timer;
    add_repeating_timer_us(-HALF_US, on_half, nullptr, &timer);   // 負の周期: 呼び始めの間隔 (5-7)
    while (true) tight_loop_contents();
}
```

ビルドは 6-18 と同じ手順で、`CMakeLists.txt` の最後の行と `verilate.sh` を次に替える。

```cmake
add_soft_fpga(keypad_pico keypad_pico.cpp keypad_scan)
```

`verilate.sh`:

```bash
#!/bin/sh
# Verilog を C++ にする (sfa-dev のコンテナの中で打つ)
set -e
rm -rf vlinc && cp -r /usr/local/share/verilator/include vlinc
verilator --cc --no-timing --no-trace -Wall --prefix Vkeypad_scan --top-module keypad_scan --Mdir v_keypad_scan \
  keypad_scan.v
```

空のフォルダから作ってビルドし、`build/keypad_pico.uf2` (95 744 バイト) ができた。`keypad_pico.cpp` に警告は出なかった。**実機では動かしていない。**

## 動かす — PC のシミュレーション

試験 `sim/14-keypad-scan-tb.v` は、キーパッドを「押したキーの行が L なら、その列を L にする」モデルにし、16 個のキーを 1 つずつ押す。
押し始めと離し際の 5 ms は、0.5 ms ごとにでたらめに付いたり離れたりする (跳ね)。押している時間は 100 ms、押す時刻は走査に対して 1 ms ずつずらした。

```bash
# WSL2 の bash
iverilog -g2012 -o tb sim/14-keypad-scan.v sim/14-keypad-scan-tb.v && vvp -n tb
```

```text
16 keys with 5 ms bounce: valid 16, wrong code 0, keys not exactly once 0
press to valid: 16..27 ms
PASS
```

- 16 個とも、跳ねがあっても `valid` はちょうど 1 回で、番号も合った
- 押し始めてから `valid` までは 16〜27 ms。5 回の走査 (20 ms) に、跳ねの長さと、どの行を走査している所で押したかが足される

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0〜DIO11 を Enable。DIO は 3.3 V。GND を共通にする (0-4)。DIO0〜DIO7 は行と列の写し |
| バス | DIO11〜DIO8 を 1 本のバス (10 進) にして、キーの番号を読む |
| 時間軸 | 8 ms/div (10 目盛で 80 ms)。標本化 100 kS/s (80 ms で 8000 標本) |
| トリガ | DIO5 (C1) の立ち下がり。キー 5 を押して止める |

一番速い変化は行の 1 ms で、100 kS/s はその 100 倍。写しはクロックごとにしか変わらないので、行を放した後に列がプルアップで H に戻るまでの時間 (数 µs と見積もった) を見るなら、DIO を b 行に挿し替える。

## Logic に見えるはずの画面

`sim/14-keypad-scan-wave-tb.v` で、キー 5 (R1・C1) を 10〜50 ms に跳ねなしで押した。0 ms はリセットを解いた所。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/06-state-machines/logic/14-keypad-scan.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図3 R1 を L にしたときだけ C1 が L (写し)。5 回続いた 32 ms に番号 5
device: ad3
time: 8ms/div
sample: 100kHz
signals:
  R0: dio0 pattern 0111 bit 1ms repeat
  R1: dio1 pattern 1011 bit 1ms repeat
  R2: dio2 pattern 1101 bit 1ms repeat
  R3: dio3 pattern 1110 bit 1ms repeat
  C0: dio4 high
  C1: dio5 edges 0s=1 13ms=0 14ms=1 17ms=0 18ms=1 21ms=0 22ms=1 25ms=0 26ms=1 29ms=0 30ms=1 33ms=0 34ms=1 37ms=0 38ms=1 41ms=0 42ms=1 45ms=0 46ms=1 49ms=0 50ms=1
  C2: dio6 high
  C3: dio7 high
  K0: dio8 edges 0s=0 32ms=1
  K1: dio9 low
  K2: dio10 edges 0s=0 32ms=1
  K3: dio11 low
buses:
  Code: K3..K0 dec
cursors: [13.5ms, 32.5ms]
trigger: C1 falling at 13ms
```

</details>

- R0〜R3 は 1 ms ずつ順に L になる。4 ms で一回り
- キーを押した後、R1 が L の間 (13・17・21・… ms) だけ C1 が L になる。X1 (13.5 ms) が最初
- 5 回目 (29 ms) の走査が終わる 32 ms に番号 5 (`0101`) が出る。X2 (32.5 ms)。ΔX (Δ はデルタ) = 19 ms
- 50 ms に離すと C1 は L にならなくなる。番号は次のキーを押すまで 5 のまま。離したのを認めるのは 72 ms (`pressed` は GP25 の LED なので Logic には出ない)

## 見るべき値

シミュレーションの値。実機では測っていない。実機では、Logic で行の並びと押したときの列、番号が出る時刻を読み、表に書き加える。

| 見る所 | シミュレーション | 実機 (測って書く) |
| --- | --- | --- |
| 1 行を L にしている時間 | 1 ms (4 行で 4 ms) | |
| 最初に C1 が L になってから番号が出るまで (図3 の ΔX) | 19 ms | |
| 押してから `valid` まで (跳ね 5 ms つき) | 16〜27 ms | |
| 離してから認めるまで (跳ねなし) | 22 ms (50 ms → 72 ms) | |
| 16 個のキーの番号 | 全部合った (跳ね 5 ms つき) | |
| Tang Nano 9K 向けの大きさ (`synth_gowin`) | FF 21・LUT 62 | |

## シミュレーションでの確かめ (対象外を含む)

本文の `keypad_scan` は `sim/14-keypad-scan.v` の写しで、試験は `sim/14-keypad-scan-tb.v`、図3 は `sim/14-keypad-scan-wave-tb.v` の出力から写した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`verilator --lint-only -Wall`) | 警告なし | 0 件 | 合った |
| 試験 (Icarus Verilog 12.0) | 本文の 3 行 | 同じ 3 行 | 合った |
| 同じ試験 (Verilator 5.042、`--binary --timing`) | `PASS` | `PASS`。`$random` の跳ねが違うので遅れは 16〜25 ms | 合った |
| 図3 の 80 ms | レーンとバスの値 | 全クロックで同じ (`pressed` は 32 ms に 1、72 ms に 0) | 合った |
| 大きさ (`yosys -p "read_verilog 14-keypad-scan.v; synth_gowin -top keypad_scan; stat"`) | FF 21・LUT 62 | DFFR 3・DFFRE 18、LUT1 36・LUT2 9・LUT3 8・LUT4 9 (ほかに ALU 3・MUX2_LUT5〜8 34) | 合った |
| `.uf2` のビルド (`sfa-dev:local` の Verilator 5.048、`wb-pico-sdk` の Pico SDK 2.2.0) | 95 744 バイト | 95 744 バイト。`.cpp` の警告 0 件 | 合った |

確かめられなかったもの。

- Pico 2 への書き込み、実物のキーパッドの跳ねと線の並び、AD3 での測定
- 行のピンを出力と入力で切り替えたときの実際の電圧の変わり方 (プルアップで H に戻る時間)。写しには出ない
- picoemu (5-2) での確かめ。この題では回していない
- 2 つ以上のキーを同時に押したときの振る舞い (試験は 1 つずつ押しただけ)

## 出典

自作。行を順に L にして列を読む走査は、キーボードとキーパッドの読み方の定番である。
跳ねの取り方は 6-3、クロックの固定は 5-7、Pico 2 のビルドは 5-1 と 6-18。
Pico 2 で Verilog を動かす形は [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4) の `verilator-TD4/main.cpp`。
参考: [Keyboard matrix circuit (Wikipedia、英語)](https://en.wikipedia.org/wiki/Keyboard_matrix_circuit)
