---
book: fpga
chapter: 8
id: 8-31
title: 打った字をモールス符号で鳴らす — USB シリアルから受けて 15 WPM、キークリックフィルタ付き
tier: 100
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-19
---

# 8-31 打った字をモールス符号で鳴らす — USB シリアルから受けて 15 WPM、キークリックフィルタ付き

> [!WARNING]
> **2026-12-19 に Tang Nano 20K の SRAM へ書き込み、PC から「sos」を送って鳴った音を耳で確かめた。LED は確かめていない。キークリックフィルタは、同じ作りの 8-32 の回路で耳で確かめた。**
> Verilog は lint・PC のシミュレーション・ビットストリーム作りまで通し、実機の試験 (`npm run fpga:hw 8-31`。S2 を JTAG から押し、USB シリアルで `PARIS#` を打ち、鳴った音の数と長さを JTAG で読む) も合格した。
> 「見るべき値」の表の実機の欄のほかは、計算値とシミュレーションの値。
> **2026-12-22 に足した RGB LED の送信ランプ (8-32 と同じ) は、実機で確かめていない** (PC のシミュレーションと、ビットストリーム作りまで)。

PC の端末で打った字を、ボードのスピーカーからモールス符号で鳴らす。7 章で作った UART の受信と FIFO、8-26 のボードの USB シリアル、
8-29 の矩形波と状態機械を 1 つにまとめる題。

| 部品 | 出どころ | この題での役 |
| --- | --- | --- |
| `uart_rx` | [7-2](../07-serial/02-uart-rx.md) | PC から 115 200 bps で字を受ける |
| `fifo8` | [7-10](../07-serial/10-fifo-echo.md) | 受けた字を 16 字までためる。モールスは 1 字に 1 秒近くかかるので、打つ速さに追いつかない |
| `uart_tx` | [7-1](../07-serial/01-uart-tx.md) | 鳴らし始めた字を PC へ送り返す。どこまで鳴ったかが端末で分かる |
| `i2s_tx` | [15-10](../15-tang-nano/10-i2s-audio.md) | ボードのアンプへ送る (8-28・8-29 と同じ) |
| `ws2812_tx` | [7-12](../07-serial/12-ws2812.md) | ボードの RGB LED を、音が出ている間だけ赤く点ける (送信ランプ。8-32 と同じ) |

新しい原理は、**符号の表を引いて、要素 (短点・長点) と間の長さを単位で数える状態機械**と、**音の入り切りを滑らかにするキークリックフィルタ**。
有名な電文と交信の例を順に鳴らす形は、次の [8-32](32-morse-examples.md) で足す。
回路とつなぎ方は 8-28 と同じで、スピーカーを `SPEAKER_P` と `SPEAKER_N` の間につなぐ (8-28 の図1 と「接続時の注意」)。PC とは書き込みに使う USB ケーブルでつながる (8-26)。

前の題と同じ基板をそのまま使い、プログラムだけを替える題なので、AD3・オシロの図は 8-28 を指して載せない。
実体配線図は、ボードの LED の見え方を示す 1 枚 (「RGB LED」の図1) だけ載せる。配線は 8-28 の図1 と同じ。

## モールス符号の決まり

国際モールス符号 ([ITU-R M.1677-1](https://www.itu.int/rec/R-REC-M.1677-1-200910-I/en)) は、長さをすべて**単位** (短点の長さ) で決めている。

| 何 | 長さ |
| --- | --- |
| 短点 (・) | 1 単位 |
| 長点 (−) | 3 単位 |
| 1 字の中の要素の間 | 1 単位 |
| 字の間 | 3 単位 |
| 語の間 | 7 単位 |

速さは WPM (1 分に送る語の数) で言い、語の長さは「PARIS」と語の間で 50 単位と数える。15 WPM なら 1 分に 750 単位で、1 単位は 60 ÷ 750 = 80 ms。
この題は 15 WPM にした (20 WPM も試したが、耳で聞くには少し速かった)。音は聞き取りやすい 700 Hz 前後にした。

## キークリックフィルタ

無線のモールス (CW) は、搬送波を入れたり切ったりして送る。急に入り切りすると信号の帯域が広がり、上下の周波数へはみ出した雑音になる。
これを**キークリック**と呼び、入り切りをゆるやかにして防ぐ ([Wikipedia の Continuous wave の「Key clicks」](https://en.wikipedia.org/wiki/Continuous_wave))。
スピーカーで鳴らす音でも同じで、大きさが急に変わる瞬間に「プチッ」という音が混じりやすい。

この回路は電波を出さないが、送信機と同じ考えで、音の大きさを**包絡線** `env` に沿って 256 標本 (5.46 ms) かけて上げ下げする。
`env` は音を出す間 1 標本に 1 ずつ 256 まで上がり、止めると 0 まで下がる。大きさは 2048 × (3t² − 2t³) (t = `env` ÷ 256) で、
両端の傾きが 0 になる滑らかな形 ([smoothstep](https://en.wikipedia.org/wiki/Smoothstep)。二乗余弦 (1 − cos πt) ÷ 2 とほぼ同じ)。

| `env` | 0 | 64 | 128 | 192 | 256 |
| --- | --- | --- | --- | --- | --- |
| 大きさ | 0 | 320 | 1024 | 1728 | 2048 |

立ち上がりも立ち下がりも、大きさが半分 (1024) になるのは入り切りの 128 標本後。**半分の大きさで測ると、要素の長さは 1 単位・3 単位のまま**変わらない。
送信機では、立ち上がりと立ち下がりが 5〜7 ms あればクリックが消えるとされる ([QST 1966 年 10 月号「Why Key Clicks?」](https://rfcafe.com/references/qst/why-key-clicks-october-1966-qst.htm))。5.46 ms はこの範囲に入る。

## Verilog

`top.v`。`uart_rx.v`・`uart_tx.v`・`fifo8.v`・`i2s_tx.v` は、上の表の題の物を同じフォルダに置く
(リポジトリでは `06-fpga/07-serial/sim/02-uart-rx.v`・`01-uart-tx.v`・`10-fifo-echo.v`、`06-fpga/15-tang-nano/sim/10-i2s-audio-i2s.v`)。

```verilog
// Tang Nano 20K の最上位。USB シリアル (115 200 bps) で受けた字を、モールス符号にしてスピーカーで鳴らす。
//   - 速さは 15 WPM (1 単位 = 短点 = 80 ms)、音は約 710 Hz
//   - 短点 1・長点 3 単位、符号の中の間 1・字の間 3・語の間 7 単位 (国際モールス符号、ITU-R M.1677)
//   - 受けた字は 16 字の FIFO にためる。鳴らし始めた字を PC へ送り返す (どこまで鳴ったかが端末で分かる)
//   - A〜Z (小文字も)・0〜9・空白を鳴らす。ほかの字は読み飛ばす
//   - キークリックフィルタ: 音の大きさを 256 標本 (5.46 ms) かけて滑らかに上げ下げする
//   - LED0 は実行中の印で点滅、LED1 は鳴らす字が残っている間、LED2 は音が出ている間に点く。S2 で始めの状態に戻る
//   - ボードの RGB LED は送信ランプ: 音が出ている間は赤 (8-32 と同じ)
// 部品: uart_rx (7-2)・uart_tx (7-1)・fifo8 (7-10)・ws2812_tx (7-12)・i2s_tx (15-10)。矩形波は 8-29 と同じ
module top #(
    parameter [13:0] UNIT  = 14'd3750,  // 1 単位の標本の数。3 750 ÷ 46 875 = 80 ms (15 WPM)
    parameter [5:0]  HALF  = 6'd33,     // 音の半周期の標本の数。46 875 ÷ (2 × 33) = 710.2 Hz
    parameter [14:0] BLINK = 15'd23438, // LED0 の点滅の半周期。0.5 秒
    parameter        CLK_HZ = 27_000_000, // クロックの周波数と UART の速さ (実機テストで UART を速めるため)
    parameter        BAUD   = 115_200
) (
    input        clk,                   // 4 番ピン。ボードの 27 MHz
    input        s2,                    // 87 番ピン。ボタン S2 (押すと 1)。始めの状態に戻る
    input        rxd,                   // 70 番ピン。PC → FPGA (ボードの USB シリアル)
    output       txd,                   // 69 番ピン。FPGA → PC
    output       pa_en,                 // 51 番ピン
    output       bclk,                  // 56 番ピン
    output       lrclk,                 // 55 番ピン
    output       din,                   // 54 番ピン
    output       rgb,                   // 79 番ピン。ボードの RGB LED (WS2812) の DIN
    output [5:0] led_n                  // 15〜20 番ピン。ボードの LED (0 で点く)
);
    // 字から符号: {長さ 3 ビット, 符号 5 ビット}。符号は左詰めで、1 つめの要素が 4 番。0 が短点、1 が長点。長さ 0 は表に無い字
    function [7:0] morse(input [7:0] c);
        case (c)
            "A": morse = {3'd2, 5'b01000};  "B": morse = {3'd4, 5'b10000};  "C": morse = {3'd4, 5'b10100};
            "D": morse = {3'd3, 5'b10000};  "E": morse = {3'd1, 5'b00000};  "F": morse = {3'd4, 5'b00100};
            "G": morse = {3'd3, 5'b11000};  "H": morse = {3'd4, 5'b00000};  "I": morse = {3'd2, 5'b00000};
            "J": morse = {3'd4, 5'b01110};  "K": morse = {3'd3, 5'b10100};  "L": morse = {3'd4, 5'b01000};
            "M": morse = {3'd2, 5'b11000};  "N": morse = {3'd2, 5'b10000};  "O": morse = {3'd3, 5'b11100};
            "P": morse = {3'd4, 5'b01100};  "Q": morse = {3'd4, 5'b11010};  "R": morse = {3'd3, 5'b01000};
            "S": morse = {3'd3, 5'b00000};  "T": morse = {3'd1, 5'b10000};  "U": morse = {3'd3, 5'b00100};
            "V": morse = {3'd4, 5'b00010};  "W": morse = {3'd3, 5'b01100};  "X": morse = {3'd4, 5'b10010};
            "Y": morse = {3'd4, 5'b10110};  "Z": morse = {3'd4, 5'b11000};
            "0": morse = {3'd5, 5'b11111};  "1": morse = {3'd5, 5'b01111};  "2": morse = {3'd5, 5'b00111};
            "3": morse = {3'd5, 5'b00011};  "4": morse = {3'd5, 5'b00001};  "5": morse = {3'd5, 5'b00000};
            "6": morse = {3'd5, 5'b10000};  "7": morse = {3'd5, 5'b11000};  "8": morse = {3'd5, 5'b11100};
            "9": morse = {3'd5, 5'b11110};
            default: morse = 8'h00;
        endcase
    endfunction

    // 書き込んだ直後の 8 クロックはリセット (8-26 と同じ。uart_rx を決まった状態から始める)。S2 もリセット
    reg [3:0] por;
    reg [1:0] b2;
    initial begin por = 4'd0; b2 = 2'b00; end
    always @(posedge clk) begin
        if (!por[3]) por <= por + 4'd1;
        b2 <= {b2[0], s2};
    end
    wire rst = !por[3] || b2[1];

    // PC から受けて FIFO へ
    wire [7:0] rx_data, q;
    wire       rx_valid, rx_err, rx_smp, full, empty;
    wire [4:0] level;
    wire       pop;
    uart_rx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_rx (
        .clk(clk), .rst(rst), .rxd(rxd), .data(rx_data), .valid(rx_valid), .frame_err(rx_err), .sample(rx_smp));
    fifo8 #(.AW(4)) u_fifo (
        .clk(clk), .rst(rst), .push(rx_valid), .din(rx_data), .pop(pop), .dout(q), .full(full), .empty(empty), .count(level));

    // 字の大文字・符号・空白か
    wire [7:0] up    = (q >= "a" && q <= "z") ? q - 8'd32 : q;
    wire [7:0] code  = morse(up);
    wire       space = (q == " ");
    wire       known = (code[7:5] != 3'd0) || space;

    localparam [1:0] IDLE = 2'd0, ON = 2'd1, OFF = 2'd2;
    reg [1:0]  state;
    reg [2:0]  len, idx;                // 符号の長さと、次に鳴らす要素の番号
    reg [4:0]  pat;                     // 符号 (左詰め)
    reg [13:0] rem_lo;                  // 1 単位の中の残り
    reg [2:0]  rem_u;                   // 残りの単位の数 - 1
    reg [5:0]  nfr;
    reg        hi;
    reg [8:0]  env;                     // キークリックフィルタの包絡線 (0〜256)。音の大きさは amp
    reg [15:0] sample;
    reg [14:0] bcnt;
    reg        blink;
    wire       tick;
    initial begin
        state = IDLE; len = 3'd0; idx = 3'd0; pat = 5'd0; rem_lo = 14'd0; rem_u = 3'd0;
        nfr = 6'd0; hi = 1'b0; env = 9'd0; sample = 16'd0; bcnt = 15'd0; blink = 1'b1;
    end

    assign pop = tick && (state == IDLE) && !empty;   // 1 標本に 1 回まで取り出す
    wire   tone = (state == ON);

    // 包絡線から音の大きさ: 2048 × (3t² − 2t³)、t = env ÷ 256。二乗余弦 (1 − cos πt) ÷ 2 とほぼ同じ形で、両端の傾きが 0
    wire [17:0] e2  = env * env;
    wire [26:0] e3  = e2 * env;
    /* verilator lint_off UNUSEDSIGNAL */
    wire [27:0] s3  = 28'd768 * e2 - {e3, 1'b0};  // 2^24 × (3t² − 2t³)。下の 13 ビットは捨てる
    /* verilator lint_on UNUSEDSIGNAL */
    wire [11:0] amp = s3[24:13];                   // ÷ 2^13 で 0〜2048
    wire   done = (rem_lo == 14'd0) && (rem_u == 3'd0);  // 今の要素か間が終わった

    // n 単位を待つ: rem_u = n - 1、rem_lo = UNIT - 1 から数え下げる
    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE; len <= 3'd0; idx <= 3'd0; pat <= 5'd0; rem_lo <= 14'd0; rem_u <= 3'd0;
            nfr <= 6'd0; hi <= 1'b0; env <= 9'd0; sample <= 16'd0; bcnt <= 15'd0; blink <= 1'b1;
        end else if (tick) begin
            if (bcnt == BLINK - 15'd1) begin bcnt <= 15'd0; blink <= ~blink; end
            else bcnt <= bcnt + 15'd1;

            case (state)
                IDLE: if (!empty && known) begin
                    rem_lo <= UNIT - 14'd1;
                    if (space) begin                      // 語の間: 前の字の後の 3 単位に 4 単位を足して 7
                        rem_u <= 3'd3; state <= OFF; len <= 3'd0; idx <= 3'd0;
                    end else begin                        // 1 つめの要素を鳴らす
                        len <= code[7:5]; pat <= code[4:0]; idx <= 3'd1;
                        rem_u <= code[4] ? 3'd2 : 3'd0;   // 長点 3 単位、短点 1 単位
                        state <= ON;
                    end
                end
                ON: if (done) begin                       // 要素を鳴らし終えた。間を置く
                    rem_lo <= UNIT - 14'd1;
                    rem_u  <= (idx == len) ? 3'd2 : 3'd0; // 字の終わりなら 3 単位、途中なら 1 単位
                    state  <= OFF;
                end else if (rem_lo == 14'd0) begin
                    rem_lo <= UNIT - 14'd1; rem_u <= rem_u - 3'd1;
                end else
                    rem_lo <= rem_lo - 14'd1;
                default: if (done) begin                  // OFF: 間を置き終えた
                    if (idx == len) state <= IDLE;        // 字の終わり (語の間も len = idx = 0)
                    else begin                            // 次の要素
                        rem_lo <= UNIT - 14'd1;
                        rem_u  <= pat[3'd4 - idx] ? 3'd2 : 3'd0;
                        idx    <= idx + 3'd1;
                        state  <= ON;
                    end
                end else if (rem_lo == 14'd0) begin
                    rem_lo <= UNIT - 14'd1; rem_u <= rem_u - 3'd1;
                end else
                    rem_lo <= rem_lo - 14'd1;
            endcase

            // キークリックフィルタ: 音を急に入り切りすると「プチッ」と鳴り、帯域も広がる。
            // 包絡線 env を 1 標本に 1 ずつ上げ下げし、256 標本 (5.46 ms) かけて大きさを 0 と 2048 の間で滑らかに変える
            if (tone) begin if (env != 9'd256) env <= env + 9'd1; end
            else if (env != 9'd0) env <= env - 9'd1;
            if (tone || env != 9'd0) begin                // 矩形波 (8-29 と同じ)。止まり際は包絡線が 0 になるまで鳴らす
                sample <= hi ? {4'd0, amp} : -{4'd0, amp};
                if (nfr == HALF - 6'd1) begin nfr <= 6'd0; hi <= ~hi; end
                else nfr <= nfr + 6'd1;
            end else begin
                nfr <= 6'd0; hi <= 1'b0; sample <= 16'd0;
            end
        end
    end

    // 鳴らし始めた字を PC へ送り返す (小文字は大文字にして)
    wire tx_busy;
    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(up), .start(pop && known), .txd(txd), .busy(tx_busy));

    // RGB LED: 音が出ている間は赤 (明るさは 255 の約 1/8。15-1 と同じ)、ほかは消す。送り終えたら今の色を送り直す (約 331 µs ごと)
    wire ws_busy, ws_done;
    reg  ws_start;
    initial ws_start = 1'b0;
    always @(posedge clk) ws_start <= !rst && !ws_busy && !ws_start;
    ws2812_tx u_ws (.clk(clk), .rst(rst), .start(ws_start), .grb({8'd0, tone ? 8'd31 : 8'd0, 8'd0}),
                    .dout(rgb), .busy(ws_busy), .done(ws_done));

    i2s_tx u_i2s (.clk(clk), .left(sample), .right(sample),
                  .bclk(bclk), .lrclk(lrclk), .din(din), .tick(tick));

    assign pa_en = 1'b1;
    assign led_n = ~{3'b000, tone, (state != IDLE) || !empty, blink};

    wire unused = &{1'b0, rx_err, rx_smp, full, level, tx_busy, ws_done};
endmodule
```

- **符号の表は `morse` の関数。** 長さ 3 ビットと、左詰めの符号 5 ビット (0 が短点、1 が長点) を返す。表に無い字は長さ 0 で、読み飛ばす
- **時間は標本で数える。** 1 単位は 3 750 標本 (`UNIT`)。`rem_u` に「残りの単位 - 1」、`rem_lo` に「単位の中の残り」を入れて数え下げる。
  長点は `rem_u = 2` で 3 単位、字の終わりの間も `rem_u = 2` で 3 単位
- **状態は 3 つ。** `IDLE` (FIFO から次の字を待つ)、`ON` (要素を鳴らす)、`OFF` (間を置く)。要素を鳴らし終えるたびに `OFF` へ移り、
  字の終わりなら 3 単位、途中なら 1 単位待つ
- **空白は語の間。** 前の字の終わりで 3 単位待っているので、空白では 4 単位を足して 7 単位にする
- **キークリックフィルタは `env` と `amp`。** `env` を 1 標本に 1 ずつ上げ下げし、`amp` = 2048 × (3t² − 2t³) を掛け算 2 つで求める。
  音を止めても、`env` が 0 に戻るまで矩形波を回し続ける
- **字を送り返すのは鳴らし始めた時。** FIFO から取り出す時 (`pop`) に、大文字にした字を `uart_tx` へ渡す。表に無い字は送り返さない
- **リセットは 2 つ。** 書き込んだ直後の 8 クロック (8-26 と同じ) と、S2 を押している間。どちらも FIFO を空にし、鳴っている字を止める
- LED は 0 で点く。LED0 は 0.5 秒ごとの点滅 (実行中の印)、LED1 は鳴らす字が残っている間、LED2 は音が出ている間
- ボードの RGB LED は送信ランプ。音が出ている間だけ赤く点く (8-32 と同じ回路。下の「RGB LED」)

制約ファイル `top.cst`。8-29 から S1 を除き、USB シリアルの 2 本 (8-26 と同じ) を足した。RGB LED は 79 番ピン (7-12 と同じ)。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "pa_en" 51;
IO_PORT "pa_en" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "bclk" 56;
IO_PORT "bclk" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "lrclk" 55;
IO_PORT "lrclk" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "din" 54;
IO_PORT "din" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "s2" 87;
IO_PORT "s2" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "rxd" 70;
IO_PORT "rxd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "txd" 69;
IO_PORT "txd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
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
IO_LOC "rgb" 79;
IO_PORT "rgb" IO_TYPE=LVCMOS33 DRIVE=8;
```

合成から書き込みまでは 8-28 と同じ 4 手で、読む Verilog が 6 つになる。

```bash
# WSL2 の bash (top.v・uart_rx.v・uart_tx.v・fifo8.v・ws2812.v・i2s_tx.v・top.cst を置いたフォルダで)
yosys -p "read_verilog top.v uart_rx.v uart_tx.v fifo8.v ws2812.v i2s_tx.v; synth_gowin -family gw2a -top top -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

書き込んだら端末を開いて字を打つ。ポートの名前は 8-26 と同じ (`/dev/ttyUSB1`)。打った字はすぐには画面に出ず、鳴り始めた時に大文字で返ってくる。

```bash
# WSL2 の bash
python3 -m serial.tools.miniterm /dev/ttyUSB1 115200
```

VS Code の拡張「Serial Monitor」でもよい (ポートに `/dev/ttyUSB1`、速さに 115 200 を選ぶ)。

## RGB LED

ボードの RGB LED は送信ランプにする。音が出ている間 (状態が `ON` の間) だけ赤く点き、符号の間の無音では消える。
回路は [8-32](32-morse-examples.md) と同じで、[7-12](../07-serial/12-ws2812.md) の `ws2812_tx` に、音が出ているかで赤 (31、255 の約 1/8) か消灯の色を渡し、送り終えるたびに送り直す (約 331 µs ごと)。
モールスの音は振幅がいつも同じなので、8-29 のレベルメーターでは色が変わらない。音の入り切りが見える送信ランプのほうが、符号を目で追える。
図1 は、`sos` を鳴らしていて音が出ている間のボードの LED。LED0 は実行中の印で点滅し、LED1 (鳴らす字が残っている) と LED2 (音が出ている) が点き、RGB LED は赤。LED の周りだけを切り抜いて描いた。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/31-morse.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図1 音が出ている間 (LED の周り)
board: full
view: U1.LED U1.WS2812
parts:
  U1: tang-nano-20k @ b10 led=1,2 blink=0 rgb=red
  W1:
    type: usb-cable
    from: U1.USB
  SP1: speaker b36 b32 8Ω
wires:
  - U1.SPEAKER_P -- a36 orange
  - U1.SPEAKER_N -- a32 blue
```

</details>

## 音の高さと長さ

| 何 | 計算 | 値 |
| --- | --- | --- |
| 音 | 46 875 ÷ (2 × 33) | 710.2 Hz |
| 1 単位 | 3 750 ÷ 46 875 | 80.00 ms (15 WPM) |
| 「SOS」(・・・ −−− ・・・) | 5 + 3 + 11 + 3 + 5 単位 | 27 単位 = 2.16 秒 |
| 音の立ち上がり・立ち下がり | 256 ÷ 46 875 | 5.46 ms (10〜90 % は約 3.3 ms) |

音の大きさは 8-28 と同じ (振幅 2048、8 Ω で約 6 mW)。

## シミュレーションでの確かめ

テストベンチ (`sim/31-morse-tb.v`) は PC の役で、`PARIS PARIS sos#` を 115 200 bps で送る。鳴った音を I2S で読み、大きさが半分 (1024) を超えている間と超えていない間を単位で数え、
短点・長点・字の間・語の間に分けて字に戻す。送り返された字も txd から読む。27 MHz で 12 秒ぶんシミュレーションするので、5 分ほどかかる。

```bash
# WSL2 の bash (sim のフォルダで)
iverilog -g2012 -s tb_morse -o tb 31-morse-tb.v 31-morse-top.v ../../07-serial/sim/01-uart-tx.v ../../07-serial/sim/02-uart-rx.v \
    ../../07-serial/sim/10-fifo-echo.v ../../07-serial/sim/12-ws2812.v ../../15-tang-nano/sim/10-i2s-audio-i2s.v
vvp tb
```

```text
聞こえた字: "PARIS PARIS SOS"
エコー    : "PARIS PARIS SOS"
短点と長点の長さ: 1.000〜3.000 単位、1 単位 80.00 ms、音 710.2 Hz
キークリックフィルタ: 最初の音の立ち上がりで 0 と ±2048 の間にいた標本 252 = 5.38 ms
PARIS 1 語 (語の間を含む): 4.0001 秒 = 50.0 単位 → 15.00 WPM
LED2 が音と合わないクロック 0、LED1 (鳴らす字が残っている) 0、pa_en = 1
RGB LED: 読んだ色 36339 回、赤 14292 回、音と合わない色 0 回
31-morse-tb.v:152: $finish called at 12002388888888960 (1fs)
```

- 鳴った符号を字に戻すと、送った字と同じになる。小文字の `sos` は大文字として鳴り、表に無い `#` は読み飛ばされた
- 振幅の半分で測った短点と長点は、ちょうど 1 単位と 3 単位。1 単位は 80 ms、音は 710.2 Hz
- 最初の音は、0 から ±2048 まで 5.38 ms (252 標本) かけて大きくなる (キークリックフィルタ)
- 「PARIS」1 語と語の間で 50 単位 = 4 秒、つまり 15 WPM
- LED2 は音が出ている間だけ点き、最後には LED1 (鳴らす字が残っている) が消える
- RGB LED は、読んだ色が全部、その時の音と合った (音が出ている間は赤、ほかは消灯)

Verilator 5.053 の lint (`-Wall`) は、ファイル名とモジュール名の違い (DECLFILENAME) のほかは何も言わない。
合成・配置配線 (OSS CAD Suite 2026-12-20 の Yosys 0.72+34・nextpnr-himbaechel 0.11.1-218) の結果は次のとおり。掛け算器はキークリックフィルタの分。

| 見る所 | 結果 |
| --- | --- |
| LUT4・ALU・DFF・IOB | 584・230・246・15 (送信ランプを足す前は Yosys 0.70+16 で 544・220・209・14) |
| RAM16SDP4 | 2 |
| ブロック RAM | 0 / 46 |
| 掛け算器 | MULT18X18 1・MULT9X9 1 |
| 最高の周波数の見積り | 117.04 MHz (27 MHz で PASS。足す前は 141.34 MHz) |

## 見るべき値

| 項目 | 見るべき値 | 実機 (聞いて・見て書く) |
| --- | --- | --- |
| `sos` を送る | ・・・ −−− ・・・ と鳴り、端末に `SOS` が 1 字ずつ返る | 鳴った。返った字も `SOS` (2026-12-19)。20 WPM では少し速く、15 WPM でちょうどよかった |
| 端末から字を打つ | 打った字が鳴る | VS Code のシリアルモニターから打った字が鳴った (2026-12-19) |
| キークリックフィルタ | 音の入り切りで「プチッ」と鳴らず、柔らかく始まって終わる | 8-32 の回路 (同じ作り) で柔らかく聞こえた (2026-12-19) |
| 表に無い字 (`#` など) | 鳴らず、返ってこない | |
| 速く 20 字ほど打つ | 鳴っている字のほかに 16 字まで (FIFO の深さ) 順に鳴る。あふれた字は捨てられる | |
| LED | LED0 が点滅、LED1 は鳴らす字が残っている間、LED2 は音が出ている間 | |
| RGB LED | 音が出ている間だけ赤く点く (LED2 と同じ時) | 未確認 |
| S2 を押す | 鳴っている字とためた字が消え、音が止まる | |

## 出典

自作。モールス符号の表と長さは [ITU-R M.1677-1 International Morse code](https://www.itu.int/rec/R-REC-M.1677-1-200910-I/en)。
キークリックは [Wikipedia の Continuous wave の「Key clicks」](https://en.wikipedia.org/wiki/Continuous_wave) と [QST 1966 年 10 月号「Why Key Clicks?」](https://rfcafe.com/references/qst/why-key-clicks-october-1966-qst.htm)、
包絡線の形は [Smoothstep](https://en.wikipedia.org/wiki/Smoothstep)。ピンと部品の出典は 8-28、USB シリアルは 8-26、I2S の決まりは 15-10 の出典と同じ。
