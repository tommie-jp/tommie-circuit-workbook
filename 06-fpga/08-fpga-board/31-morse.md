---
book: fpga
chapter: 8
id: 8-31
title: モールス符号を鳴らす — 有名な電文と交信の例、打った字を 15 WPM で
tier: 100
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-19
---

# 8-31 モールス符号を鳴らす — 有名な電文と交信の例、打った字を 15 WPM で

> [!WARNING]
> **2026-12-19 に Tang Nano 20K の SRAM へ書き込み、例の再生・S2 での停止と再開・PC から打った字の音を耳で確かめ、LED1〜LED5 と RGB LED も目で確かめた。キークリックフィルタを入れた後の音も、入り切りが柔らかいことを耳で確かめた。**
> Verilog は Verilator の lint を通し、PC のシミュレーションで鳴らした符号を字に戻し、Yosys・nextpnr・gowin_pack でビットストリーム作りまで通した。
> 2026-12-19 に実機の試験 (`npm run fpga:hw 8-31`) も合格した。実際の速さで回し、ボタンを JTAG から押し、鳴った音の長さを JTAG で読んで、
> 例の 1 番と PC から USB シリアルで打った `PARIS` を確かめる (わざと O の符号を変えた回路は不合格になる)。
> 「見るべき値」の表の実機の欄のほかは、計算値とシミュレーションの値。

ボードのスピーカーからモールス符号を鳴らす。動き出すとすぐ、有名な電文とアマチュア無線の交信の例を順に鳴らし、
S2 で止めると、PC の端末で打った字を鳴らす。7 章で作った UART の受信と FIFO と WS2812、8-26 のボードの USB シリアル、
8-29 の矩形波と状態機械を 1 つにまとめる題。

| 部品 | 出どころ | この題での役 |
| --- | --- | --- |
| `uart_rx` | [7-2](../07-serial/02-uart-rx.md) | PC から 115 200 bps で字を受ける |
| `fifo8` | [7-10](../07-serial/10-fifo-echo.md) | 受けた字を 16 字までためる。モールスは 1 字に 1 秒近くかかるので、打つ速さに追いつかない |
| `uart_tx` | [7-1](../07-serial/01-uart-tx.md) | 鳴らし始めた字を PC へ送り返す。どこまで鳴ったかが端末で分かる |
| `ws2812_tx` | [7-12](../07-serial/12-ws2812.md) | ボードの RGB LED を、音が出ている間だけ赤く点ける |
| `i2s_tx` | [15-10](../15-tang-nano/10-i2s-audio.md) | ボードのアンプへ送る (8-28・8-29 と同じ) |

新しい原理は、**符号の表を引いて、要素 (短点・長点) と間の長さを単位で数える状態機械**と、**鳴らす字を例の表 (ROM) と FIFO から選ぶこと**、
**音の入り切りを滑らかにするキークリックフィルタ**の 3 つ。
回路とつなぎ方は 8-28 と同じで、スピーカーを `SPEAKER_P` と `SPEAKER_N` の間につなぐ (8-28 の図1 と「接続時の注意」)。PC とは書き込みに使う USB ケーブルでつながる (8-26)。

前の題と同じ基板をそのまま使い、プログラムだけを替える題なので、実体配線図・AD3・オシロの図は 8-28 を指して載せない。

> [!CAUTION]
> SOS・CQD は遭難信号。**電波で出してよいのは遭難したときだけ**。この題はスピーカーと LED で鳴らすだけで、電波は出さない
> (下の「モールスと無線の注意」)。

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

立ち上がりも立ち下がりも、大きさが半分 (1024) になるのは入り切りの 128 標本後。**半分の大きさで測ると、要素の長さは 1 単位・3 単位のまま**変わらない
(止めた後の 5.46 ms は、次の間の頭に食い込む)。
送信機では、立ち上がりと立ち下がりが 5〜7 ms あればクリックが消えるとされる ([QST 1966 年 10 月号「Why Key Clicks?」](https://rfcafe.com/references/qst/why-key-clicks-october-1966-qst.htm))。5.46 ms はこの範囲に入る。
包絡線を要素の長さの外に足すと短点が重く (長く) 聞こえ、内に取ると軽く聞こえる。この回路はどちらにも寄せない。

音そのものは 8-29 と同じ矩形波で、3 倍・5 倍…の音 (奇数倍音) を含むので、正弦波より硬く聞こえる。

BK (`−・・・−・−`、送信を相手に返す) と SK (`・・・−・−`、交信の終わり) は、2 字を字の間をあけずに続けて送る**略符号**。
この回路は 1 字として表に入れ、例の表では `[` と `]` で書く。

## 例の表

例は `examples.hex` に 1 字 1 語 (ASCII) で並べ、`0A` で例の終わり、`00` で表の終わりにする。例の間は 1 秒あけ、14 番の次は 1 番に戻る。
鳴らしている例の番号を LED1〜LED5 に 2 進数で出す (LED1 が最下位)。

| 番号 | 電文 | 何か |
| --- | --- | --- |
| 1 | `SOS` | 遭難信号。本来は字の間をあけない略符号だが、この回路は S・O・S と 3 字で送る |
| 2 | `WHAT HATH GOD WROUGHT` | モールスが初めて公に送った電文 (1844 年) |
| 3 | `CQD CQD SOS SOS DE MGY` | タイタニック号 (呼出符号 MGY) の遭難信号 (1912 年)。古い CQD と新しい SOS を聞き比べる |
| 4 | `QRL?` | ここから交信の流れ。この周波数は使用中か |
| 5 | `CQ CQ CQ DE Q1ABC Q1ABC Q1ABC K` | 呼び出し。DE = こちらは、K = どうぞ |
| 6 | `Q1ABC DE Q1XYZ Q1XYZ K` | 呼び出しに応える。相手は 1 回、自分は 2 回 |
| 7 | `QRZ? DE Q1ABC K` | 誰に呼ばれたか分からない |
| 8 | `Q1XYZ DE Q1ABC GM UR RST 599 599 NAME TARO QTH TOKYO HW? BK` | 信号の報告 (RST = 了解度・強さ・音色)・名前・場所 (QTH) |
| 9 | `PSE AGN NAME? PSE QRS` | 名前をもう一度、遅く (QRS) 送ってほしい |
| 10 | `RIG IC-7300 PWR 100W ANT DIPOLE WX SUNNY` | 無線機・出力・アンテナ・天気 |
| 11 | `PSE QSL VIA BURO TNX` | 交信の証 (QSL カード) はビューロー (転送の窓口) 経由で |
| 12 | `TNX FER QSO 73 TU SK E E` | 終わり。73 = お元気で、E E = 最後の短点 2 つ |
| 13 | `CQ TEST DE Q1ABC Q1ABC TEST` | コンテストの呼び出し |
| 14 | `Q1ABC 5NN 001 TU` | コンテストの報告。599 の 9 を N に略し、001 は通し番号 |

Q1ABC と Q1XYZ は説明のための例の呼出符号で、どの局にも割り当てられることがない。ITU は Q で始まる呼出符号の系列を割り当てない
(Q 符号と紛れるため。根拠は[おまけ](31-morse/README.md)の「例の呼出符号」)。

## モールスと無線の注意

この題は電波を出さない。**電波を出すには免許が要り ([電波法](https://laws.e-gov.go.jp/law/325AC0000000131) 4 条)、遭難していないのに遭難通信を出すと
3 月以上 10 年以下の拘禁刑 (同 106 条 2 項)**。SOS・CQD の例は、スピーカーで聞くだけにする。
罰則の詳しい所、アマチュア無線の資格、和文モールス、覚え方 (Farnsworth 法)、耳の守り方、SOS の音を動画で人に見せるときの注意は、
[おまけ](31-morse/README.md)の「モールスと無線の注意」にまとめた。

## Verilog

`top.v`。`uart_rx.v`・`uart_tx.v`・`fifo8.v`・`ws2812.v`・`i2s_tx.v` は、上の表の題の物を同じフォルダに置く
(リポジトリでは `06-fpga/07-serial/sim/02-uart-rx.v`・`01-uart-tx.v`・`10-fifo-echo.v`・`12-ws2812.v`、`06-fpga/15-tang-nano/sim/10-i2s-audio-i2s.v`)。
例の表 `examples.hex` も同じフォルダに置く (リポジトリでは `06-fpga/08-fpga-board/sim/31-morse-examples.hex`)。

```verilog
// Tang Nano 20K の最上位。USB シリアル (115 200 bps) で受けた字を、モールス符号にしてスピーカーで鳴らす。
//   - 速さは 15 WPM (1 単位 = 短点 = 80 ms)、音は約 710 Hz
//   - 短点 1・長点 3 単位、符号の中の間 1・字の間 3・語の間 7 単位 (国際モールス符号、ITU-R M.1677)
//   - 受けた字は 16 字の FIFO にためる。鳴らし始めた字を PC へ送り返す (どこまで鳴ったかが端末で分かる)
//   - A〜Z (小文字も)・0〜9・? - /・空白と、略符号 BK ([)・SK (]) を鳴らす。ほかの字は読み飛ばす
//   - 動き出すとすぐ、例 (有名な電文とアマチュア無線の交信) を 1 番から順に鳴らす。例の間は 1 秒あけ、最後の次は 1 番へ。
//     S2 を押すと止まり、シリアルの字を鳴らす (例を鳴らしている間に受けた字は FIFO にたまっていて、その後に鳴る)。
//     もう一度押すと、例を 1 番から鳴らし直す
//   - LED0 は実行中の印で点滅。LED1〜LED5 は鳴らしている例の番号を 2 進数で出す (LED1 が最下位)
//   - RGB LED (WS2812) は、音が出ている間だけ赤く点く。S1 で始めの状態に戻る
// 部品: uart_rx (7-2)・uart_tx (7-1)・fifo8 (7-10)・ws2812_tx (7-12)・i2s_tx (15-10)。矩形波は 8-29 と同じ
module top #(
    parameter [13:0] UNIT  = 14'd3750,  // 1 単位の標本の数。3 750 ÷ 46 875 = 80 ms (15 WPM)
    parameter [5:0]  HALF  = 6'd33,     // 音の半周期の標本の数。46 875 ÷ (2 × 33) = 710.2 Hz
    parameter [14:0] BLINK = 15'd23438, // LED0 の点滅の半周期。0.5 秒
    parameter [15:0] PAUSE = 16'd46875, // 例の間に足す休み。1 秒
    parameter [8:0]  DEB   = 9'd469,    // S2 を読む間隔。0.01 秒 (チャタリングをまたぐ)
    parameter        EXAMPLES = "examples.hex",   // 例の表のファイル
    parameter        CLK_HZ = 27_000_000, // クロックの周波数と UART の速さ (実機テストで UART を速めるため)
    parameter        BAUD   = 115_200
) (
    input        clk,                   // 4 番ピン。ボードの 27 MHz
    input        s1,                    // 88 番ピン。ボタン S1 (押すと 1)。始めの状態に戻る
    input        s2,                    // 87 番ピン。ボタン S2 (押すと 1)。例を止める・鳴らし直す
    input        rxd,                   // 70 番ピン。PC → FPGA (ボードの USB シリアル)
    output       txd,                   // 69 番ピン。FPGA → PC
    output       pa_en,                 // 51 番ピン
    output       bclk,                  // 56 番ピン
    output       lrclk,                 // 55 番ピン
    output       din,                   // 54 番ピン
    output       rgb,                   // 79 番ピン。ボードの RGB LED (WS2812) の DIN
    output [5:0] led_n                  // 15〜20 番ピン。ボードの LED (0 で点く)
);
    // 字から符号: {長さ 3 ビット, 符号 7 ビット}。符号は左詰めで、1 つめの要素が 6 番。0 が短点、1 が長点。長さ 0 は表に無い字
    // BK・SK は字の間をあけずに続けて送る略符号なので、1 字として表に入れる ([ と ])
    function [9:0] morse(input [7:0] c);
        case (c)
            "A": morse = {3'd2, 7'b0100000};  "B": morse = {3'd4, 7'b1000000};  "C": morse = {3'd4, 7'b1010000};
            "D": morse = {3'd3, 7'b1000000};  "E": morse = {3'd1, 7'b0000000};  "F": morse = {3'd4, 7'b0010000};
            "G": morse = {3'd3, 7'b1100000};  "H": morse = {3'd4, 7'b0000000};  "I": morse = {3'd2, 7'b0000000};
            "J": morse = {3'd4, 7'b0111000};  "K": morse = {3'd3, 7'b1010000};  "L": morse = {3'd4, 7'b0100000};
            "M": morse = {3'd2, 7'b1100000};  "N": morse = {3'd2, 7'b1000000};  "O": morse = {3'd3, 7'b1110000};
            "P": morse = {3'd4, 7'b0110000};  "Q": morse = {3'd4, 7'b1101000};  "R": morse = {3'd3, 7'b0100000};
            "S": morse = {3'd3, 7'b0000000};  "T": morse = {3'd1, 7'b1000000};  "U": morse = {3'd3, 7'b0010000};
            "V": morse = {3'd4, 7'b0001000};  "W": morse = {3'd3, 7'b0110000};  "X": morse = {3'd4, 7'b1001000};
            "Y": morse = {3'd4, 7'b1011000};  "Z": morse = {3'd4, 7'b1100000};  "0": morse = {3'd5, 7'b1111100};
            "1": morse = {3'd5, 7'b0111100};  "2": morse = {3'd5, 7'b0011100};  "3": morse = {3'd5, 7'b0001100};
            "4": morse = {3'd5, 7'b0000100};  "5": morse = {3'd5, 7'b0000000};  "6": morse = {3'd5, 7'b1000000};
            "7": morse = {3'd5, 7'b1100000};  "8": morse = {3'd5, 7'b1110000};  "9": morse = {3'd5, 7'b1111000};
            "?": morse = {3'd6, 7'b0011000};  "-": morse = {3'd6, 7'b1000010};  "/": morse = {3'd5, 7'b1001000};
            "[": morse = {3'd7, 7'b1000101};  "]": morse = {3'd6, 7'b0001010};
            default: morse = 10'd0;
        endcase
    endfunction

    localparam EWORDS = 338;              // 例の表の語の数 (表の終わりの 00 を含む)
    // 例の表。1 語 8 ビットで 1 字 (ASCII)。0A で例の終わり、00 で表の終わり
    reg [7:0] erom [0:511];
    initial $readmemh(EXAMPLES, erom, 0, EWORDS - 1);

    // 書き込んだ直後の 8 クロックはリセット (8-26 と同じ。uart_rx を決まった状態から始める)。S1 もリセット
    reg [3:0] por;
    reg [1:0] b1, b2;
    initial begin por = 4'd0; b1 = 2'b00; b2 = 2'b00; end
    always @(posedge clk) begin
        if (!por[3]) por <= por + 4'd1;
        b1 <= {b1[0], s1};
        b2 <= {b2[0], s2};
    end
    wire rst = !por[3] || b1[1];

    // PC から受けて FIFO へ
    wire [7:0] rx_data, q;
    wire       rx_valid, rx_err, rx_smp, full, empty;
    wire [4:0] level;
    wire       pop;
    uart_rx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_rx (
        .clk(clk), .rst(rst), .rxd(rxd), .data(rx_data), .valid(rx_valid), .frame_err(rx_err), .sample(rx_smp));
    fifo8 #(.AW(4)) u_fifo (
        .clk(clk), .rst(rst), .push(rx_valid), .din(rx_data), .pop(pop), .dout(q), .full(full), .empty(empty), .count(level));

    // 次に鳴らす字: 例を鳴らしている間は例の表から、ほかは FIFO から
    reg        demo;                    // 1 で例を鳴らしている (動き出した時は 1)
    reg [8:0]  eaddr;                   // 例の表の番地
    reg [7:0]  ech;                     // 例の表から読んだ字 (クロックで読む)
    reg [4:0]  ex;                      // 例の番号 (1〜)
    always @(posedge clk) ech <= erom[eaddr];

    wire [7:0] c     = demo ? ech : q;
    wire       have  = demo ? 1'b1 : !empty;
    wire [7:0] up    = (c >= "a" && c <= "z") ? c - 8'd32 : c;
    wire [9:0] code  = morse(up);
    wire       space = (c == " ");
    wire       known = (code[9:7] != 3'd0) || space;
    wire       eol   = demo && (ech == 8'h0A);     // 例の終わり

    localparam [1:0] IDLE = 2'd0, ON = 2'd1, OFF = 2'd2, REST = 2'd3;
    reg [1:0]  state;
    reg [2:0]  len, idx;                // 符号の長さと、次に鳴らす要素の番号
    reg [6:0]  pat;                     // 符号 (左詰め)
    reg [13:0] rem_lo;                  // 1 単位の中の残り
    reg [2:0]  rem_u;                   // 残りの単位の数 - 1
    reg [15:0] rest;                    // 例の間の休みの残り
    reg [5:0]  nfr;
    reg        hi;
    reg [8:0]  env;                     // キークリックフィルタの包絡線 (0〜256)。音の大きさは shape(env)
    reg [15:0] sample;
    reg [14:0] bcnt;
    reg        blink;
    reg [8:0]  dcnt;                    // S2 を読む間隔を数える
    reg        btn, press;              // 10 ms ごとに読んだ S2、押した瞬間
    reg [7:0]  tx_ch;                   // PC へ送り返す字
    reg        tx_go;
    wire       tick;
    initial begin
        state = IDLE; len = 3'd0; idx = 3'd0; pat = 7'd0; rem_lo = 14'd0; rem_u = 3'd0; rest = 16'd0;
        nfr = 6'd0; hi = 1'b0; env = 9'd0; sample = 16'd0; bcnt = 15'd0; blink = 1'b1;
        dcnt = 9'd0; btn = 1'b0; press = 1'b0; demo = 1'b1; eaddr = 9'd0; ech = 8'd0; ex = 5'd1; tx_ch = 8'd0; tx_go = 1'b0;
    end

    assign pop = tick && !demo && !press && (state == IDLE) && !empty;   // FIFO から 1 標本に 1 回まで取り出す
    wire   take = tick && !press && (state == IDLE) && have;             // 次の字を取る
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
        tx_go <= 1'b0;
        if (rst) begin
            state <= IDLE; len <= 3'd0; idx <= 3'd0; pat <= 7'd0; rem_lo <= 14'd0; rem_u <= 3'd0; rest <= 16'd0;
            nfr <= 6'd0; hi <= 1'b0; env <= 9'd0; sample <= 16'd0; bcnt <= 15'd0; blink <= 1'b1;
            dcnt <= 9'd0; btn <= 1'b0; press <= 1'b0; demo <= 1'b1; eaddr <= 9'd0; ex <= 5'd1;
        end else if (tick) begin
            if (bcnt == BLINK - 15'd1) begin bcnt <= 15'd0; blink <= ~blink; end
            else bcnt <= bcnt + 15'd1;

            // S2 は 10 ms ごとに読む。前に読んだ値が 0 で今が 1 なら、押した瞬間
            press <= 1'b0;
            if (dcnt == DEB - 9'd1) begin
                dcnt  <= 9'd0;
                btn   <= b2[1];
                press <= b2[1] & ~btn;
            end else
                dcnt <= dcnt + 9'd1;

            if (press) begin                              // 例を止める・1 番から鳴らし直す。鳴りかけの字は止める
                demo  <= ~demo;
                eaddr <= 9'd0; ex <= 5'd1;
                state <= IDLE; rem_lo <= 14'd0; rem_u <= 3'd0;
            end else case (state)
                IDLE: if (take) begin
                    if (demo) eaddr <= eaddr + 9'd1;      // 次の字へ (表の字はクロックで読むので、次の標本までに届く)
                    rem_lo <= UNIT - 14'd1;
                    if (eol) begin                        // 例の終わり: 改行を送り返し、1 秒休む
                        tx_ch <= 8'h0A; tx_go <= 1'b1;
                        rest  <= PAUSE - 16'd1; state <= REST;
                    end else if (known) begin
                        tx_ch <= up; tx_go <= 1'b1;
                        if (space) begin                  // 語の間: 前の字の後の 3 単位に 4 単位を足して 7
                            rem_u <= 3'd3; state <= OFF; len <= 3'd0; idx <= 3'd0;
                        end else begin                    // 1 つめの要素を鳴らす
                            len <= code[9:7]; pat <= code[6:0]; idx <= 3'd1;
                            rem_u <= code[6] ? 3'd2 : 3'd0;   // 長点 3 単位、短点 1 単位
                            state <= ON;
                        end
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
                OFF: if (done) begin                      // 間を置き終えた
                    if (idx == len) state <= IDLE;        // 字の終わり (語の間も len = idx = 0)
                    else begin                            // 次の要素
                        rem_lo <= UNIT - 14'd1;
                        rem_u  <= pat[3'd6 - idx] ? 3'd2 : 3'd0;
                        idx    <= idx + 3'd1;
                        state  <= ON;
                    end
                end else if (rem_lo == 14'd0) begin
                    rem_lo <= UNIT - 14'd1; rem_u <= rem_u - 3'd1;
                end else
                    rem_lo <= rem_lo - 14'd1;
                default: if (rest == 16'd0) begin         // REST: 例の間の休みが終わった。次の例へ
                    state <= IDLE;
                    if (ech == 8'h00) begin eaddr <= 9'd0; ex <= 5'd1; end   // 表の終わり: 1 番へ
                    else ex <= ex + 5'd1;
                end else
                    rest <= rest - 16'd1;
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

    // 鳴らし始めた字を PC へ送り返す (小文字は大文字にして。例の終わりは改行)
    wire tx_busy;
    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(tx_ch), .start(tx_go), .txd(txd), .busy(tx_busy));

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
    assign led_n = ~{demo ? ex : 5'd0, blink};

    wire unused = &{1'b0, rx_err, rx_smp, full, level, tx_busy, ws_done};
endmodule
```

- **符号の表は `morse` の関数。** 長さ 3 ビットと、左詰めの符号 7 ビット (0 が短点、1 が長点) を返す。表に無い字は長さ 0 で、読み飛ばす
- **例の表は ROM。** `$readmemh` で `examples.hex` を読む。番地 `eaddr` の字をクロックで読む (`ech`) ので、ブロック RAM に入る
- **鳴らす字は 2 か所から選ぶ。** `demo` が 1 の間は例の表から、0 の間は FIFO から取る。動き出した時は 1
- **時間は標本で数える。** 1 単位は 3 750 標本 (`UNIT`)。`rem_u` に「残りの単位 - 1」、`rem_lo` に「単位の中の残り」を入れて数え下げる。
  長点は `rem_u = 2` で 3 単位、字の終わりの間も `rem_u = 2` で 3 単位
- **状態は 4 つ。** `IDLE` (次の字を待つ)、`ON` (要素を鳴らす)、`OFF` (間を置く)、`REST` (例の間の 1 秒)。要素を鳴らし終えるたびに `OFF` へ移り、
  字の終わりなら 3 単位、途中なら 1 単位待つ
- **空白は語の間。** 前の字の終わりで 3 単位待っているので、空白では 4 単位を足して 7 単位にする
- **S2 は 10 ms ごとに読む。** 前に読んだ値が 0 で今が 1 なら押した瞬間で、`demo` を裏返す。鳴りかけの字は止め、例は 1 番からやり直す。
  例を鳴らしている間に PC から受けた字は FIFO にたまっていて、止めた後に鳴る
- **キークリックフィルタは `env` と `amp`。** `env` を 1 標本に 1 ずつ上げ下げし、`amp` = 2048 × (3t² − 2t³) を掛け算 2 つで求める。
  音を止めても、`env` が 0 に戻るまで矩形波を回し続ける
- **字を送り返すのは鳴らし始めた時。** 大文字にした字を `uart_tx` へ渡す。例の終わりでは改行を送る。表に無い字は送り返さない
- **リセットは 2 つ。** 書き込んだ直後の 8 クロック (8-26 と同じ) と、S1 を押している間。どちらも FIFO を空にし、例の 1 番から鳴らし直す
- LED は 0 で点く。LED0 は 0.5 秒ごとの点滅 (実行中の印)、LED1〜LED5 は例の番号 (止めている間は消える)。RGB LED は約 331 µs ごとに色を送り直す
- `CLK_HZ` と `BAUD` は試験で UART を速めるための引数。ボードでは既定の値のまま使う

制約ファイル `top.cst`。8-29 に、USB シリアルの 2 本 (8-26 と同じ) と RGB LED (7-12 と同じ 79 番ピン) を足した。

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
IO_LOC "s1" 88;
IO_PORT "s1" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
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
# WSL2 の bash (top.v・uart_rx.v・uart_tx.v・fifo8.v・ws2812.v・i2s_tx.v・examples.hex・top.cst を置いたフォルダで)
yosys -p "read_verilog top.v uart_rx.v uart_tx.v fifo8.v ws2812.v i2s_tx.v; synth_gowin -family gw2a -top top -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

書き込むと、すぐに例の 1 番 (SOS) から鳴り始める。端末を開くと、鳴り始めた字が大文字で返ってくる。ポートの名前は 8-26 と同じ (`/dev/ttyUSB1`)。
S2 を押して例を止めてから字を打つと、打った字が鳴る。

```bash
# WSL2 の bash
python3 -m serial.tools.miniterm /dev/ttyUSB1 115200
```

VS Code の拡張「Serial Monitor」でもよい (ポートに `/dev/ttyUSB1`、速さに 115 200 を選ぶ)。

## 音の高さと長さ

| 何 | 計算 | 値 |
| --- | --- | --- |
| 音 | 46 875 ÷ (2 × 33) | 710.2 Hz |
| 1 単位 | 3 750 ÷ 46 875 | 80.00 ms (15 WPM) |
| 「SOS」(・・・ −−− ・・・) | 5 + 3 + 11 + 3 + 5 単位 | 27 単位 = 2.16 秒 |
| 例の間 | 字の間 3 単位 + 46 875 標本 | 1.24 秒 |
| 音の立ち上がり・立ち下がり | 256 ÷ 46 875 | 5.46 ms (10〜90 % は約 3.3 ms) |

音の大きさは 8-28 と同じ (振幅 2048、8 Ω で約 6 mW)。

## シミュレーションでの確かめ

テストベンチ (`sim/31-morse-tb.v`) は PC とボタンの役。動き出すと例が鳴るので、その間に `PARIS sos?#` を 115 200 bps で送っておく。
6.4 秒で S2 を押して例を止め、ためた字を鳴らし、15 秒でもう一度押して例を 1 番から鳴らし直す。
鳴った音を I2S で読み、大きさが半分 (1024) を超えている間と超えていない間を単位で数え、短点・長点・字の間・語の間に分けて字に戻す。
送り返された字は txd から、RGB LED の色は WS2812 の線から読む。27 MHz で 18 秒ぶんシミュレーションするので、15 分ほどかかる。

```bash
# WSL2 の bash (sim のフォルダで)
iverilog -g2012 -s tb_morse -o tb 31-morse-tb.v 31-morse-top.v ../../07-serial/sim/01-uart-tx.v ../../07-serial/sim/02-uart-rx.v \
    ../../07-serial/sim/10-fifo-echo.v ../../07-serial/sim/12-ws2812.v ../../15-tang-nano/sim/10-i2s-audio-i2s.v
vvp tb
```

```text
聞こえた字: "SOS WHATPARIS SOS? SOS"
エコー    : "SOS|WHAT PARIS SOS?SOS|"
短点と長点の長さ: 1.000〜3.000 単位、1 単位 80.00 ms、音 710.2 Hz
キークリックフィルタ: 最初の音の立ち上がりで 0 と ±2048 の間にいた標本 252 = 5.38 ms
PARIS 1 語 (語の間を含む): 4.0001 秒 = 50.0 単位 → 15.00 WPM
LED1〜LED5 (例の番号) が合わない要素 0 / 57、終わりの LED1〜LED5 = 1
RGB LED: 読んだ色 54382 回、赤 23010 回、音と合わない色 0 回、pa_en = 1
31-morse-tb.v:168: $finish called at 17961954861111160 (1fs)
```

- 鳴った符号を字に戻すと、例の 1 番と 2 番の始め (`SOS WHAT`)、止めた後にためた字 (`PARIS SOS?`)、鳴らし直した例の 1 番 (`SOS`) になる。
  小文字の `sos` は大文字として鳴り、表に無い `#` は読み飛ばされた。エコーの `|` は例の終わりの改行
- 振幅の半分で測った短点と長点はちょうど 1 単位と 3 単位。1 単位は 80 ms、音は 710.2 Hz
- 最初の音は、0 から ±2048 まで 5.38 ms (252 標本) かけて大きくなる (キークリックフィルタ。0 になる端の数標本は数えない)
- 「PARIS」1 語と語の間で 50 単位 = 4 秒、つまり 15 WPM
- LED1〜LED5 は、どの音の鳴り始めでも例の番号 (止めている間は 0) と合い、RGB LED は音が出ている間だけ赤になった

Verilator 5.053 の lint (`-Wall`) は、ファイル名とモジュール名の違い (DECLFILENAME) のほかは何も言わない。
合成・配置配線 (Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179) の結果は次のとおり。FIFO の 16 字は LUT で作る小さな RAM (RAM16SDP4) に、例の表はブロック RAM に、キークリックフィルタの掛け算は掛け算器 (MULT18X18・MULT9X9) に入った。

| 見る所 | 結果 |
| --- | --- |
| LUT4・ALU・DFF・IOB | 816・280・301・16 |
| RAM16SDP4 | 2 |
| ブロック RAM | 1 / 46 |
| 掛け算器 | MULT18X18 1・MULT9X9 1 |
| 最高の周波数の見積り | 119.13 MHz (27 MHz で PASS) |

## 見るべき値

| 項目 | 見るべき値 | 実機 (聞いて・見て書く) |
| --- | --- | --- |
| 書き込む | 例の 1 番 (SOS) からすぐ鳴り始め、1 秒あけて次の例へ進む | 鳴った (2026-12-19) |
| LED1〜LED5 | 鳴らしている例の番号を 2 進数で出す | 合っていた (2026-12-19) |
| RGB LED | 音が出ている間だけ赤く点く | 合っていた (2026-12-19) |
| S2 を押す | 例が止まり、LED1〜LED5 が消える。もう一度押すと 1 番から鳴らし直す | 止まり、1 番から鳴り直した (2026-12-19) |
| 止めて `sos` を送る | ・・・ −−− ・・・ と鳴り、端末に `SOS` が 1 字ずつ返る | 鳴った。返った字も `SOS` (2026-12-19)。20 WPM では少し速く、15 WPM でちょうどよかった |
| 止めて端末から字を打つ | 打った字が鳴る | VS Code のシリアルモニターから打った字が鳴った (2026-12-19) |
| キークリックフィルタ | 音の入り切りで「プチッ」と鳴らず、柔らかく始まって終わる | 柔らかく聞こえた (2026-12-19) |
| 表に無い字 (`#` など) | 鳴らず、返ってこない | |
| 速く 20 字ほど打つ | 鳴っている字のほかに 16 字まで (FIFO の深さ) 順に鳴る。あふれた字は捨てられる | |
| S1 を押す | 鳴っている字とためた字が消え、例の 1 番から鳴らし直す | 実機の試験で、JTAG から押して確かめた (2026-12-19) |

## 出典

自作。モールス符号の表と長さは [ITU-R M.1677-1 International Morse code](https://www.itu.int/rec/R-REC-M.1677-1-200910-I/en)。
キークリックは [Wikipedia の Continuous wave の「Key clicks」](https://en.wikipedia.org/wiki/Continuous_wave)、包絡線の形は [Smoothstep](https://en.wikipedia.org/wiki/Smoothstep)。
ピンと部品の出典は 8-28、USB シリアルは 8-26、RGB LED は 7-12、I2S の決まりは 15-10 の出典と同じ。
