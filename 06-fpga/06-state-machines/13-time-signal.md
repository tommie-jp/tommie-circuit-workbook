---
book: fpga
chapter: 6
id: 6-13
title: 時報の状態遷移を Verilog に移す — 440 Hz を 3 回数えて 880 Hz
tier: 200
source: 自作
board: BB
device: PICO
hwtest: 2026-12-17
---

# 6-13 時報の状態遷移を Verilog に移す — 440 Hz を 3 回数えて 880 Hz

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は PC のシミュレーションで確かめ、Pico 2 のプログラムは `.uf2` までのビルドを確かめた。
> Pico 2 への書き込み、LED の点灯、AD3 での測定はしていない。「見るべき値」はシミュレーションの値で、測った値ではない。

ラジオの時報 (予報音の 440 Hz が 1 秒おきに 3 回、正時に 880 Hz) を聞き分けて正時のパルスを出す回路を、
[05-etc 2-4](../../05-etc/02-radio-clock/04-state-machine.md) は 74HC の IC 12 個 (4 つのユニット) で設計した。
この題では、同じ設計を Verilog 1 本に書き直し、Pico 2 の Soft-FPGA で動かす。

書き直しで変えるのはクロックだけである。2-4 は 8 Hz のクロックで全部の IC を動かした。
この本の Soft-FPGA は 5-7 の方法で **1 kHz** に固定するので、125 クロックごとに 1 回だけ 1 になる刻み `tick` を作り、
2-4 の回路の全部のフリップフロップを「`tick` の立ち上がりでだけ動く」ように書く。こうすると、8 Hz で動く回路と同じ順に動く。

| 2-4 のユニット | IC | Verilog |
| --- | --- | --- |
| (8 Hz のクロック) | CD4040 の Q12 | `div` を 0〜124 で回し、`tick = (div == 124)` |
| 1 同期とエッジ検出 | 74HC74・74HC04・74HC08 | `a1` `a2` `b1` `b2` と `e440 = a1 & ~a2` |
| 2 間隔タイマと窓 | 74HC163・74HC08・74HC02 | `tm` (4 ビット)、`w`、`to` |
| 3 状態を動かす条件 | 74HC86・74HC08・74HC32・74HC02 | 次の状態の `always @(*)` |
| 4 状態レジスタと出力 | 74HC163・74HC08 | `st` と `assign out` |

信号の意味 (E440・W・TO・ST) と状態遷移図は 2-4 のまま使う。この題では再掲しない。

## Verilog

`sim/13-time-signal.v` の中身。2-4 の「状態の動き」の表を、上から順に `if` と `case` に写した。

```verilog
// 時報の状態遷移 (05-etc 2-4 の設計を Verilog に移した物)。
// 1 kHz のクロックを 125 で割った 8 Hz の刻み (tick) で、2-4 の 8 Hz クロックの回路と同じに動く
module time_signal #(
    parameter DIV = 125                // 1 kHz ÷ 125 = 8 Hz
) (
    input        clk,                  // 1 kHz (5-7 で固定)
    input        rst,
    input        t440,                 // 440 Hz を聞いている間 1 (外から。クロックと関係なく変わる)
    input        t880,                 // 880 Hz を聞いている間 1
    output       out,                  // 正時パルス (0.125 s)
    output [1:0] state,                // ST (S0〜S3)
    output [3:0] timer                 // 間隔タイマ TM
);
    reg [6:0] div;
    wire      tick = (div == DIV - 1);
    always @(posedge clk)
        if (rst || tick) div <= 7'd0;
        else             div <= div + 7'd1;

    // 同期とエッジ検出: 8 Hz で標本化し、もう 1 段遅らせて立ち上がりだけを 1 刻みのパルスにする
    reg a1, a2, b1, b2;
    always @(posedge clk)
        if (rst)       {a1, a2, b1, b2} <= 4'b0000;
        else if (tick) {a1, a2, b1, b2} <= {t440, a1, t880, b1};
    wire e440 = a1 & ~a2;
    wire e880 = b1 & ~b2;

    // 間隔タイマ: E440 で 2 を読み込み、そうでなければ数える (4 ビットで回る)
    reg  [3:0] tm;
    wire       w  = (tm >= 4'd8) && (tm <= 4'd10);   // 窓: 前の E440 から 7〜9 刻み
    wire       to = (tm == 4'd11);                   // 時間切れ: 10 刻み以上
    always @(posedge clk)
        if (rst)       tm <= 4'd0;
        else if (tick) tm <= e440 ? 4'd2 : tm + 4'd1;

    // 状態 ST: 予報音を何回聞いたか
    localparam [1:0] S0 = 2'd0, S1 = 2'd1, S2 = 2'd2, S3 = 2'd3;
    reg [1:0] st, next;
    always @(*) begin
        next = st;
        if (e440)
            case (st)
                S1, S2:  next = w ? st + 2'd1 : S1;   // 窓のうちなら進む、窓の外なら数え直す
                S3:      next = S0;                   // 4 回目の 440 Hz は順番に無い
                default: next = S1;                   // S0
            endcase
        else if (e880 || to)
            next = S0;                                // 正時 (S3 で窓のうち) でも、そうでなくても待機へ
    end
    always @(posedge clk)
        if (rst)       st <= S0;
        else if (tick) st <= next;

    assign out   = (st == S3) && e880 && w;
    assign state = st;
    assign timer = tm;
endmodule
```

- `tick` は 1 kHz のクロックの 125 回に 1 回だけ 1。`a1` `tm` `st` は `else if (tick)` の中でだけ変わる。クロックを分けずに、1 本のクロックのまま遅い回路を作る書き方である (イネーブル)
- 2-4 で 74HC163 の LOAD に入れていた「E440 で 2 を読み込む」は、`tm <= e440 ? 4'd2 : tm + 4'd1` の 1 行になった
- 2-4 の表の優先順 (E440 → E880 → 時間切れ) は、`if` の並びの順で決まる
- `e440` `e880` `out` は `tick` の間の 125 クロックずっと続く。2-4 の 8 Hz の 1 クロック (0.125 s) と同じ長さのパルスになる

Verilator の lint は警告なしで通る (`verilator --lint-only -Wall time_signal.v`、確かめた)。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/06-state-machines/circuit/13-time-signal.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 AD3 が出す T440・T880 を GP2・GP3 で読み、GP15 に正時パルス
parts:
  U1: pico2 4,6 mirror
  T440: port 6.5,3.4
  T880: port 6.5,3.8
  ST1: port 6.5,4.2
  ST0: port 6.5,4.6
  OUT: port 6.5,9.8
  G0: ground 1.5,3.4
  OUT: port 10,3
  D1: led 10,3 10,5 red
  R1: resistor 10,5 10,7 330
  G1: ground 10,7
  AD:
    type: device
    at: 16.5,6
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, GND]
  T440: port 14.5,5.17
  T880: port 14.5,5.58
  OUT: port 14.5,6
  ST1: port 14.5,6.42
  ST0: port 14.5,6.83
  G2: ground 14.5,7.8
wires:
  - U1.GP2 |- 6.5,3.4
  - U1.GP3 |- 6.5,3.8
  - U1.GP4 |- 6.5,4.2
  - U1.GP5 |- 6.5,4.6
  - U1.GP15 |- 6.5,9.8
  - U1.GND38 |- 1.5,3 -- 1.5,3.4
  - AD.DIO0 |- 14.5,5.17
  - AD.DIO1 |- 14.5,5.58
  - AD.DIO2 |- 14.5,6
  - AD.DIO3 |- 14.5,6.42
  - AD.DIO4 |- 14.5,6.83
  - AD.GND |- 14.5,7.25 -- 14.5,7.8
style:
  pitch: 1.2
  grid: on
```

</details>

- 線で結ぶ代わりに、同じ名前の端子どうしがつながっている
- AD3 の DIO0・DIO1 は Patterns (出力) で、時報の検出回路 (05-etc 2-3) の T440・T880 の代わりに、決めた時刻に H を出す。DIO2〜DIO4 は Logic (入力) で、正時パルスと状態 ST を読む
- `ST1` `ST0` は状態を外から見るためだけのピンで、LED は付けない
- 2-3 の検出回路は 5 V で動く。本物の T440・T880 を Pico 2 につなぐときは、8-20 のレベル変換を挟む (Pico 2 のピンに 5 V を入れない)

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | Soft-FPGA を動かす。USB から給電 |
| D1 | 5 mm LED 赤 | 1 | 正時パルス (0.125 s 光る) |
| R1 | 330 Ω (オーム)、E24、1/4 W | 1 | LED の電流を決める |
| — | ブレッドボード (full、63 列) | 1 | |
| — | ジャンパ線 | 約 10 本 | |
| AD | Analog Discovery 3 | 1 | Patterns で T440・T880 を出し、Logic で 3 本を測る |

電源は 3.3 V (Pico 2 の GPIO)。教科書の既定の 5 V から外すのは、Pico 2 のピンに 5 V を入れると壊れるため (0-3)。
LED の電流は (3.3 V − 2.0 V) ÷ 330 Ω ≈ 3.9 mA (計算値。LED の順電圧を 2.0 V と置いた)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/06-state-machines/breadboard/13-time-signal.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 DIO0・DIO1 から GP2・GP3 へ入れ、GP4・GP5・GP15 を読む
board: full
parts:
  MCU: pico2 @ h5
  D1: led f30(A) f32(K) red i=3.9mA vf=2.0V
  R1: resistor j32 -b32 330
  AD:
    type: device
    at: bottom
    label: AD3 Patterns・Logic
    pins: [DIO0, DIO1, DIO3, DIO4, DIO2, GND]
wires:
  - j7 -- -b7 black
  - i24 -- i30 white
  - AD.DIO0 -- j8 blue
  - AD.DIO1 -- j9 blue
  - AD.DIO3 -- j10 green
  - AD.DIO4 -- j11 green
  - AD.DIO2 -- j30 green
  - AD.GND -- -b50 black
```

</details>

- Pico 2 は USB を左に向けて `@ h5` に挿す (6-2 と同じ)。下の列 (h 行) の 3 番 GND は 7 列、4〜7 番の GP2〜GP5 は 8〜11 列、20 番 GP15 は 24 列
- GND は 3 番 (7 列) から下の − レールへ。LED の 330 Ω と AD3 の GND も下の − レールに挿す
- AD3 の Patterns の 2 本 (青) は GP2・GP3 の列へ、Logic の 3 本 (緑) は GP4・GP5 の列と LED のアノードの 30 列へ、どれも j 行で挿す
- 電源は Pico 2 の USB。信号は 8 Hz の刻みで変わる物だけで、ブレッドボードの範囲に収まる

## Pico 2 のプログラム

組み方は 6-18 と同じ (5-3・5-7)。

| Verilog | Pico 2 | 向き | 設定 |
| --- | --- | --- | --- |
| `clk` | (ピンなし) | — | 500 µs (マイクロ秒) ごとのタイマ割り込みで 0 と 1 を交互に入れて評価する (5-7)。1 kHz |
| `rst` | (ピンなし) | — | 起動して最初の 2 クロックだけ 1 |
| `t440` | GP2 | 入力 | プルは使わない (AD3 が 0 か 1 に保つ) |
| `t880` | GP3 | 入力 | 同上 |
| `state[1]` `state[0]` | GP4・GP5 | 出力 | Logic で読む |
| `out` | GP15 | 出力 | D1 |
| `timer` | (ピンなし) | — | 使わない |

`time_signal_pico.cpp`:

```cpp
// 6-13 時報の状態遷移 — 5-7 の繰り返しタイマで 1 kHz に固定して time_signal を回す
#include "pico/stdlib.h"
#include "Vtime_signal.h"

constexpr uint PIN_T440 = 2;       // GP2: 440 Hz を聞いている間 H (AD3 の DIO0 が出す)
constexpr uint PIN_T880 = 3;       // GP3: 880 Hz (AD3 の DIO1)
constexpr uint PIN_ST1  = 4;       // GP4: 状態 ST の上のビット
constexpr uint PIN_ST0  = 5;       // GP5: 状態 ST の下のビット
constexpr uint PIN_OUT  = 15;      // GP15: 正時パルス (D1)
constexpr int64_t HALF_US = 500;   // 半周期 500 µs → クロック 1 kHz

static VerilatedContext ctx;
static Vtime_signal top{&ctx};
static unsigned g_clk = 0;

static bool on_half(repeating_timer_t*) {
    g_clk ^= 1u;
    if (g_clk) {                                // 立ち上がりの前に 1 回だけ読む
        top.t440 = gpio_get(PIN_T440);
        top.t880 = gpio_get(PIN_T880);
    }
    top.clk = g_clk;
    top.eval();
    gpio_put(PIN_OUT, top.out);
    gpio_put(PIN_ST1, (top.state >> 1) & 1u);
    gpio_put(PIN_ST0, top.state & 1u);
    return true;                                // 次も呼ぶ
}

int main() {
    for (uint p : {PIN_T440, PIN_T880}) {
        gpio_init(p);
        gpio_set_dir(p, GPIO_IN);               // AD3 が 0 か 1 に保つので、プルは使わない
    }
    for (uint p : {PIN_ST1, PIN_ST0, PIN_OUT}) {
        gpio_init(p);
        gpio_set_dir(p, GPIO_OUT);
    }

    // リセットを 2 クロック掛ける
    top.t440 = 0;
    top.t880 = 0;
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

- AD3 を外すと GP2・GP3 が浮き、雑音で状態が動くことがある。AD3 をつないで Patterns を動かしてから見る
- `t440` `t880` は Verilog の中で 2 段のフリップフロップで受けるので、クロックと関係なく変わってよい (9-2)

ビルドは 6-18 と同じ手順で、`CMakeLists.txt` の最後の行と `verilate.sh` を次に替える。

```cmake
add_soft_fpga(time_signal_pico time_signal_pico.cpp time_signal)
```

`verilate.sh`:

```bash
#!/bin/sh
# Verilog を C++ にする (sfa-dev のコンテナの中で打つ)
set -e
rm -rf vlinc && cp -r /usr/local/share/verilator/include vlinc
verilator --cc --no-timing --no-trace -Wall --prefix Vtime_signal --top-module time_signal --Mdir v_time_signal \
  time_signal.v
```

空のフォルダから作ってビルドし、`build/time_signal_pico.uf2` (95 232 バイト) ができた。`time_signal_pico.cpp` に警告は出なかった。**実機では動かしていない。**

## 動かす — PC のシミュレーション

試験 `sim/13-time-signal-tb.v` は、1 kHz のクロックで 2 つを調べる。

1. 2-4 の図1〜3 と同じ入力 (正しい時報、440 Hz が 4 回、2 回目が 1.5 s に遅れる) を入れ、0.125 s の刻みごとの ST と TM を、2-4 の図の並びと 1 刻みずつ比べる。
   TM の最初の 2 刻みは比べない。2-4 は 0 s に刻みを置き、こちらは 0.125 s が最初の刻みなので、数え始めが 1 つずれる
2. 時報の入る時刻を 0〜120 ms まで 5 ms ずつずらした 25 通りで、正時パルスがちょうど 1 つ出るか。880 Hz の頭からパルスまでの遅れも測る

```bash
# WSL2 の bash
iverilog -g2012 -o tb sim/13-time-signal.v sim/13-time-signal-tb.v && vvp -n tb
```

```text
figure 1 of 2-4: 33 ticks, ST differs 0, TM differs 0, pulses 1 (first at 3125 ms)
figure 2 of 2-4: 41 ticks, ST differs 0, TM differs 0, pulses 0 (first at -1 ms)
figure 3 of 2-4: 37 ticks, ST differs 0, TM differs 0, pulses 0 (first at -1 ms)
phase 0..120 ms step 5 (25 runs): runs without exactly one pulse 0
delay from 880 Hz onset to pulse: 5..125 ms
```

- 3 つの入力とも、ST と TM の並びは 2-4 の計算と 1 刻みも違わなかった。正しい時報だけでパルスが出て (3.125 s)、ほかの 2 つでは出ない
- 位相を 25 通りずらしても、パルスはいつもちょうど 1 つ
- 880 Hz の頭からパルスまでは 5〜125 ms。8 Hz で標本化するので、頭がどこに来るかで刻み 1 つ分ばらつく。時計の秒を合わせる 12-4 では、この遅れが時刻のずれになる

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Patterns | DIO0 (T440) と DIO1 (T880) を出力に。種類は Custom、1 ビットを 40 ms、100 ビット (4 s) を繰り返す。DIO0 は 1〜5・26〜30・51〜55 ビット目を H (0.04〜0.24 s・1.04〜1.24 s・2.04〜2.24 s)、DIO1 は 76〜95 ビット目を H (3.04〜3.84 s)。出力は 3.3 V (0-4) |
| Logic | DIO2 (OUT)・DIO3 (ST1)・DIO4 (ST0) を Enable し、DIO0・DIO1 も同じ画面に出す。GND を共通にする (0-4) |
| 時間軸 | 400 ms/div (10 目盛で 4 s)。標本化 1 kS/s (4 s で 4000 標本) |
| トリガ | DIO0 (T440) の立ち上がり。トリガの前を 40 ms 見せる |

一番速い変化は 0.125 s の正時パルスで、1 kS/s はその 125 倍。Patterns の 4 s の繰り返しの頭 (トリガ) を 0 s に合わせると、図3 と同じ時刻に並ぶ。

## Logic に見えるはずの画面

シミュレーションの 1 (正しい時報) の時刻を写した。880 Hz を 3.84 s で止めたのは、Patterns の 4 s の繰り返しに収めるため (止める時刻はパルスに関係しない)。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/06-state-machines/logic/13-time-signal.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図3 440 Hz の 3 回で ST が 1・2・3 と進み、880 Hz の次の刻みで正時パルス
device: ad3
time: 400ms/div
start: 0s
sample: 1kHz
signals:
  T440: dio0 edges 0s=0 40ms=1 240ms=0 1040ms=1 1240ms=0 2040ms=1 2240ms=0
  T880: dio1 edges 0s=0 3040ms=1 3840ms=0
  OUT: dio2 edges 0s=0 3125ms=1 3250ms=0
  ST1: dio3 edges 0s=0 1250ms=1 3250ms=0
  ST0: dio4 edges 0s=0 250ms=1 1250ms=0 2250ms=1 3250ms=0
buses:
  State: ST1 ST0 dec
cursors: [3040ms, 3125ms]
trigger: T440 rising at 40ms
```

</details>

- ST は 1 回目の 440 Hz の後の刻み (0.25 s) で 1、2 回目 (1.25 s) で 2、3 回目 (2.25 s) で 3 になる。2-4 の図1 と同じ時刻
- X1 (3.04 s) は 880 Hz の頭、X2 (3.125 s) は正時パルスの立ち上がり。ΔX = 85 ms は、880 Hz を 3.125 s の刻みで標本化するまでの待ち
- パルスは 0.125 s 続き、同じ 3.25 s の刻みで ST が 0 に戻る

## 見るべき値

シミュレーションの値。実機では測っていない。実機では、Logic で ST の変わり目とパルスの時刻を読み、表に書き加える。

| 見る所 | シミュレーション | 実機 (測って書く) |
| --- | --- | --- |
| ST が 1・2・3 になる時刻 | 0.25・1.25・2.25 s | |
| 正時パルスの立ち上がり (図3 の X2) | 3.125 s | |
| 正時パルスの幅 | 125 ms (刻み 1 つ) | |
| 880 Hz の頭からパルスまで (図3 の ΔX) | 85 ms (この入力)。入る時刻で 5〜125 ms | |
| 440 Hz が 4 回、2 回目が遅れる | パルスは出ない | |
| LED の電流 | 約 3.9 mA (計算値) | |
| Tang Nano 9K 向けの大きさ (`synth_gowin`) | FF 17・LUT 23 | |

実機の時刻は、5-7 で固定したクロックの正確さで決まる。1 クロックが 1.000 ms からずれれば、0.125 s の刻みも同じ割合でずれる。

## シミュレーションでの確かめ (対象外を含む)

本文の `time_signal` は `sim/13-time-signal.v` の写しで、試験は `sim/13-time-signal-tb.v`。2-4 の図1〜3 の並びは、試験の中に 16 進の数として写した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`verilator --lint-only -Wall`) | 警告なし | 0 件 | 合った |
| 試験 (Icarus Verilog 12.0) | 本文の 5 行 | 同じ 5 行 | 合った |
| 同じ試験 (Verilator 5.042、`--binary --timing`) | 同じ 5 行 | 同じ 5 行 | 合った |
| 大きさ (`yosys -p "read_verilog 13-time-signal.v; synth_gowin -top time_signal; stat"`) | FF 17・LUT 23 | DFFR 7・DFFRE 10、LUT1 10・LUT2 6・LUT4 7 (ほかに ALU 14・MUX2_LUT5〜7 10) | 合った |
| `.uf2` のビルド (`sfa-dev:local` の Verilator 5.048、`wb-pico-sdk` の Pico SDK 2.2.0) | 95 232 バイト | 95 232 バイト。`.cpp` の警告 0 件 | 合った |

確かめられなかったもの。

- Pico 2 への書き込み、AD3 の Patterns と Logic での測定、実機の 1 クロックの正確さ
- picoemu (5-2) での確かめ。この題では回していない
- 本物の時報 (05-etc 2-3 の検出回路の出力) を入れたときの動き。2-4 の注意 (T440 の H が 0.125 s より短いと取りこぼす) はこの Verilog でも同じ

## 出典

自作。設計は [05-etc 2-4](../../05-etc/02-radio-clock/04-state-machine.md) の時報の状態遷移で、この題は Verilog に書き写した物。
クロックを 1 kHz に固定する方法は 5-7、Pico 2 のビルドは 5-1 と 6-18。
Pico 2 で Verilog を動かす形は [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4) の `verilator-TD4/main.cpp`。
