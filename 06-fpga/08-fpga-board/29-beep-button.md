---
book: fpga
chapter: 8
id: 8-29
title: ボタンで鳴らす — 起動のピピピ・押している間だけ鳴る・LED で状態を見せる
tier: 100
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-19
---

# 8-29 ボタンで鳴らす — 起動のピピピ・押している間だけ鳴る・LED で状態を見せる

> [!WARNING]
> **2026-12-19 に Tang Nano 20K の SRAM へ書き込み、ピピピ・S1・S2 の動きと音の高さ (ピピピが S1 の音より 1 オクターブ余り高い) を耳で、LED0 の点滅を目で確かめた。周波数は測っていない。** Verilog は Verilator の lint を通し、PC のシミュレーションで送る値と LED を読み、
> Yosys・nextpnr・gowin_pack で Tang Nano 20K 向けのビットストリーム作りまで通した。
> 2026-12-19 に実機の試験 (`npm run fpga:hw 8-29`。FPGA の中の I2S の 3 本と LED をシミュレーションと 1 クロックずつ照合) は合格した。
> 「見るべき値」の表の実機の欄のほかは、計算値とシミュレーションの値。
> **2026-12-22 に足した RGB LED のレベルメーターは、実機で確かめていない** (PC のシミュレーションと、ビットストリーム作りまで)。

[8-28](28-beep.md) は、書き込むと鳴り続けるだけだった。この題では、同じ矩形波に**状態**と**ボタン**と **LED** を足して、使える形にする。

| 時 | 音 | LED |
| --- | --- | --- |
| 動き出した直後 | 「ピピピ」(約 1 kHz を 0.1 秒鳴らして 0.1 秒休む、を 3 回) | LED0 が 0.5 秒ごとに点滅 (実行中の印)。LED2 は音に合わせて点滅。RGB LED は緑 |
| ピピピの後 | 黙る | LED0 の点滅だけ |
| S1 を押している間 | 約 440 Hz | LED0 の点滅と LED2 |
| S2 を押す | 離したところから、ピピピをやり直す | 押している間は LED0 だけ (点灯のまま。離すと点滅を数え直す) |

新しい原理は、6 章で作った**状態機械**を音に使うこと。もう 1 つ、ボードの RGB LED を**レベルメーター** (出す音の大きさを色と明るさで見せる) にする。
メーターは部品 (`level_meter`) に分けてあり、8-30・8-33〜8-40・15-10 も同じ物をつなぐ。状態は「ピピピを鳴らしている (`BOOT`)」と「黙って S1 を待つ (`IDLE`)」の 2 つ。
回路とつなぎ方は 8-28 と同じで、スピーカーを `SPEAKER_P` と `SPEAKER_N` の間につなぐ (8-28 の図1 と「接続時の注意」)。足す部品は無い。
I2S の送り手は、15-10 の `i2s_tx` ([15-10](../15-tang-nano/10-i2s-audio.md) の「i2s_tx.v — 枠を作る」) をそのまま使う。

前の題と同じ基板をそのまま使い、プログラムだけを替える題なので、AD3・オシロの図は 8-28 を指して載せない。
実体配線図は、ボードの LED の見え方を示す 1 枚 (「RGB LED のレベルメーター」の図1) だけ載せる。配線は 8-28 の図1 と同じ。

## Verilog

`top.v`。`i2s_tx.v` は 15-10 の物、`ws2812.v` は 7-12 の物、`29-level-meter.v` と色の表 `29-level-meter.hex` は下の「RGB LED のレベルメーター」の物を同じフォルダに置く。

```verilog
// Tang Nano 20K の最上位。8-28 の「鳴るだけ」に、状態と LED とボタンを足した。
//   - LED0 は実行中の印で、0.5 秒ごとに点滅する (8-31 と同じ)
//   - 最初に「ピピピ」(約 1 kHz を 0.1 秒鳴らして 0.1 秒休む、を 3 回) と鳴らし、そのあとは黙る
//   - S1 を押している間だけ約 440 Hz を鳴らす。S2 を押すと、ピピピからやり直す
//   - 音が出ている間は LED2 を点ける
//   - ボードの RGB LED は、出す音の大きさのレベルメーター (29-level-meter.v の level_meter)
// I2S の送り手は 15-10 の i2s_tx (06-fpga/15-tang-nano/sim/10-i2s-audio-i2s.v) をそのまま使う
module top #(
    parameter [5:0]  HALF_PI = 6'd23,      // ピピピの半周期の標本の数。46 875 ÷ (2 × 23) = 1 019 Hz
    parameter [5:0]  HALF_SW = 6'd53,      // S1 の音の半周期。46 875 ÷ (2 × 53) = 442 Hz
    parameter [15:0] AMP     = 16'd2048,   // 振幅。8-28 と同じ
    parameter [12:0] STEP    = 13'd4688,   // ピピピの 1 区切りの標本の数。4 688 ÷ 46 875 = 0.1 秒
    parameter [14:0] BLINK   = 15'd23438   // LED0 の点滅の半周期。23 438 ÷ 46 875 = 0.5 秒
) (
    input        clk,                      // 4 番ピン。ボードの 27 MHz
    input        s1,                       // 88 番ピン。ボタン S1 (押すと 1)。押している間だけ鳴る
    input        s2,                       // 87 番ピン。ボタン S2 (押すと 1)。ピピピからやり直す
    output       pa_en,                    // 51 番ピン。アンプを動かす (1 で動く)
    output       bclk,                     // 56 番ピン
    output       lrclk,                    // 55 番ピン
    output       din,                      // 54 番ピン
    output [5:0] led_n,                    // 15〜20 番ピン。ボードの LED (0 で点く)
    output       rgb                       // 79 番ピン。ボードの RGB LED (WS2812) の DIN。レベルメーター
);
    localparam BOOT = 1'b0;                // ピピピを鳴らしている
    localparam IDLE = 1'b1;                // 黙って、S1 を待つ

    reg [1:0]  b1, b2;                     // ボタンはクロックと無関係に変わるので 2 段で受ける
    reg        state;
    reg [2:0]  part;                       // ピピピの区切り 0〜5。偶数で鳴らし、奇数で休む
    reg [12:0] t;                          // 区切りの中の標本の番号
    reg [5:0]  nfr;                        // 矩形波の半周期の中の標本の番号
    reg        hi;                         // 矩形波の上の半分か
    reg [15:0] sample;                     // アンプへ送る値
    reg [14:0] bcnt;                       // LED0 の点滅の時間を数える
    reg        blink;                      // 1 で LED0 が点く
    wire       tick;                       // 1 標本に 1 回、i2s_tx が 1 にする
    initial begin
        b1 = 2'b00; b2 = 2'b11;            // b2 = 11: 動き出した直後の 2 クロックは、S2 を押したのと同じ扱い
        state = BOOT; part = 3'd0; t = 13'd0; nfr = 6'd0; hi = 1'b0; sample = 16'd0; bcnt = 15'd0; blink = 1'b1;
    end

    wire       sounding = ~b2[1] & ((state == BOOT) ? ~part[0] : b1[1]);   // S2 を押している間は黙る
    wire [5:0] half     = (state == BOOT) ? HALF_PI : HALF_SW;

    always @(posedge clk) begin
        b1 <= {b1[0], s1};
        b2 <= {b2[0], s2};
        if (b2[1]) begin                   // S2: 始めの状態に戻す
            state <= BOOT; part <= 3'd0; t <= 13'd0; nfr <= 6'd0; hi <= 1'b0; sample <= 16'd0; bcnt <= 15'd0; blink <= 1'b1;
        end else if (tick) begin           // 1 標本に 1 回
            if (bcnt == BLINK - 15'd1) begin   // LED0 の点滅
                bcnt  <= 15'd0;
                blink <= ~blink;
            end else
                bcnt <= bcnt + 15'd1;
            if (state == BOOT) begin       // ピピピの時間を数える
                if (t == STEP - 13'd1) begin
                    t <= 13'd0;
                    if (part == 3'd5) state <= IDLE;
                    else              part  <= part + 3'd1;
                end else
                    t <= t + 13'd1;
            end
            if (sounding) begin            // 矩形波。8-28 と同じ作り
                sample <= hi ? AMP : -AMP;
                if (nfr >= half - 6'd1) begin
                    nfr <= 6'd0;
                    hi  <= ~hi;
                end else
                    nfr <= nfr + 6'd1;
            end else begin                 // 黙る。0 を送り、次に鳴らすときは同じ位相から
                nfr <= 6'd0; hi <= 1'b0; sample <= 16'd0;
            end
        end
    end

    i2s_tx u_i2s (.clk(clk), .left(sample), .right(sample),
                  .bclk(bclk), .lrclk(lrclk), .din(din), .tick(tick));

    assign pa_en = 1'b1;                   // アンプは止めない (止めるとプツッと鳴ることがある)
    assign led_n = ~{3'b000, sounding, 1'b0, blink};  // LED0 は点滅、LED2 は鳴っている間

    level_meter u_meter (.clk(clk), .tick(tick), .sample(sample), .rgb(rgb));   // RGB LED: 出す音の大きさ
endmodule
```

- **時間は標本で数える。** `i2s_tx` が 1 標本に 1 回 `tick` を 1 にするので、その回数で 0.1 秒 (4 688 標本) を数える。27 MHz のクロックで数えるより数が小さく、カウンタが 13 ビットで済む
- **ピピピは `part` の 0〜5。** 偶数 (0・2・4) で鳴らし、奇数で休む。5 を数え終えたら `IDLE` に移る
- **黙るときは 0 を送り、`PA_EN` と BCLK・LRCLK は止めない。** 止めるとアンプがプツッと鳴ることがある (15-10)。
  次に鳴らすときは矩形波の位相を 0 から始めるので、鳴り始めの音が毎回同じになる
- **S2 はリセットの代わり。** 押している間はどの状態も初期値に戻り、音も LED2 も止まる。離すとピピピから始まる。
  `b2` の初期値を `11` にしてあるので、動き出した直後の 2 クロックも「S2 を押している」のと同じ扱いになり、どの状態も初期値から始まる
- ボタンは 2 段の FF で受ける (15-10 と同じ)。押している間だけ鳴らすので、チャタリング (押した瞬間の数 ms の揺れ) で音が数 ms 途切れても聞き分けられない。押すたびに 1 回鳴らす形にするなら、押した瞬間を取り出し、揺れを 10 ms ほど待って除く回路が要る
- LED は 0 で点く (8-3)。LED0 は 0.5 秒 (23 438 標本) ごとに点滅させ、実行中の印にする (8-31 と同じ)。`led_n` の 2 番は `~sounding`
- **RGB LED は、アンプへ送る標本 `sample` と標本の合図 `tick` を `level_meter` に渡すだけ。** 中身は下の「RGB LED のレベルメーター」

制約ファイル `top.cst`。8-28 の 5 本に、ボタン 2 つと LED 6 つと RGB LED (7-12・15-1 と同じ 79 番ピン) を足した。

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

合成から書き込みまでは 8-28 と同じ 4 手で、読む Verilog が 4 つになる。

```bash
# WSL2 の bash (top.v・i2s_tx.v・ws2812.v・29-level-meter.v・29-level-meter.hex・top.cst を置いたフォルダで)
yosys -p "read_verilog -sv top.v i2s_tx.v ws2812.v 29-level-meter.v; synth_gowin -family gw2a -top top -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

`openFPGALoader -b tangnano20k` は SRAM に書くので、USB を抜くと消える (8-12)。電源を入れるたびにピピピと鳴らしたいときは、`-f` を付けてフラッシュに書く。

## RGB LED のレベルメーター

ボードの RGB LED (WS2812、79 番ピン) を、アンプへ送る音の大きさのメーターにする。I2S へ出す標本の絶対値のピークを追い、その大きさを色と明るさで見せる。
部品は `29-level-meter.v` の `level_meter` で、入力は標本 `sample` と標本の合図 `tick` だけ。8-30・8-33〜8-40・15-10 も同じ物をつなぐ。

```verilog
// 8-29: ボードの RGB LED (WS2812) を、出す音の大きさのレベルメーターにする (デジタルのピークメーター)。
// 1 個の LED なので、色と明るさで大きさを見せる。緑の範囲では明るさ、-18 dBFS あたりから黄、-6 dBFS より上は赤。
// 8-29 からあとの音の出る題 (8-30・8-33〜8-40・15-10) が、I2S へ出す標本 (sample) と標本の合図 (tick) をつなぐ。
//   - ピークは、上がるときはすぐ追い、下がるときは PPM と同じく 20 dB を約 1.5 秒で落とす
//     (1 標本ごとに 1/32768 ずつ減らす。時定数 0.70 秒 = 12.4 dB/秒。振幅を一定の割合で減らすと、dB では一定の速さで下がる)
//   - ピークを、2 進の桁 (4 ビット) とその下の 3 ビットで約 0.75 dB 刻みの番号 (0〜127) にし、色の表 (29-level-meter.py が書く) を引く
//   - 送るのは 7-12 の ws2812_tx (変えていない)。送り終えたら今の色を送り直す (約 331 µs ごと)
module level_meter #(
    parameter TABLE = "29-level-meter.hex"     // 色の表 (128 語。1 語 = {赤, 緑})
) (
    input               clk,
    input               tick,                  // 標本の合図 (i2s_tx の tick)
    input signed [15:0] sample,                // I2S へ出す標本
    output              rgb                    // ボードの WS2812 の DIN (79 番ピン)
);
    wire [15:0] mag = sample[15] ? 16'(-sample) : sample;   // |標本| (-32768 は 32768)
    reg  [31:0] lvl;                       // ピーク × 65536 (下の 16 ビットで、小さい値でもゆっくり減らす)
    initial lvl = 32'd0;
    always @(posedge clk) if (tick) lvl <= ({mag, 16'd0} > lvl) ? {mag, 16'd0} : lvl - (lvl >> 15);
    wire [15:0] lv = lvl[31:16];
    function [6:0] meter_idx(input [15:0] x);   // {一番上の 1 の位置, その下の 3 ビット}。0 は 0
        integer b;
        /* verilator lint_off UNUSEDSIGNAL */   // 使うのは 14〜12 ビットめだけ
        reg [15:0] y;
        /* verilator lint_on UNUSEDSIGNAL */
        begin
            meter_idx = 7'd0;
            for (b = 1; b < 16; b = b + 1)
                if (x[b]) begin
                    y = x << (15 - b);         // 一番上の 1 を 15 ビットめに寄せる
                    meter_idx = {4'(b), y[14:12]};
                end
        end
    endfunction
    reg [15:0] meter [0:127];              // {赤, 緑}
    initial $readmemh(TABLE, meter);
    wire [6:0] midx = meter_idx(lv);
    wire [7:0] red   = meter[midx][15:8];
    wire [7:0] green = meter[midx][7:0];
    wire       rbusy;
    reg        rstart;
    initial rstart = 1'b0;
    always @(posedge clk) rstart <= !rbusy && !rstart;
    /* verilator lint_off PINCONNECTEMPTY */
    ws2812_tx u_rgb (.clk(clk), .rst(1'b0), .start(rstart), .grb({green, red, 8'd0}), .dout(rgb), .busy(rbusy), .done());
    /* verilator lint_on PINCONNECTEMPTY */
endmodule
```

- 動きはデジタルのピークメーターにならう。上がるときはすぐ追い、下がるときは PPM と同じく 20 dB を約 1.5 秒で落とす
  (1 標本ごとに 1/32 768 ずつ減らす。時定数 0.70 秒で、12.4 dB/秒。振幅を一定の割合で減らすと、dB では一定の速さで下がる)。比べると、VU メーターは上がりも下がりも 300 ms
- 色はバーのメーターと同じ並び (下は緑、−18 dBFS あたりから黄、−6 dBFS より上は赤)。1 個の LED なので、RME の機器の LED のように、緑の範囲では明るさで大きさを見せる
- 目は明るさを比で感じる。そこで見た目の明るさを dB に比例させ、ガンマ 2.2 で LED の値に直す (値 = 64 × 明るさ^2.2)
- ピークを、2 進の桁 (4 ビット) とその下の 3 ビットで約 0.75 dB 刻みの番号 (0〜127) にし、128 語の色の表 `29-level-meter.hex` を引く。表は `29-level-meter.py` が書く
  (`python3 -I 29-level-meter.py`。書いた物を `sim/` に置いてある)
- 1 個の LED ではピークホールドの点を別に出せないので、付けない
- 送るのは 7-12 の `ws2812_tx` で、送り終えるたびに今の色を送り直す (約 331 µs ごと)

| ピーク (dBFS) | −60 より下 | −60〜−18 | −18〜−6 | −6〜−1 | −1 以上 |
| --- | --- | --- | --- | --- | --- |
| 色 | 消える | 緑。dB に比例して明るくなる | 緑 → 黄 | 黄 → 赤 | 赤 |
| (赤, 緑) の値 | (0, 0) | (0, 1)〜(0, 64) | (0, 64)〜(64, 64) | (64, 64)〜(64, 0) | (64, 0) |

この題の音は振幅 2048 (−24.1 dBFS) の矩形波だけなので、メーターは鳴っている間ずっと同じ緑になる。大きさで色が変わるのは、音量を替える 8-34 から。
図1 は、S1 を押して鳴らしている間のボードの LED。LED0 が点滅、LED2 が点灯、RGB LED が緑。LED の周りだけを切り抜いて描いた。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/29-beep-button.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図1 S1 を押して鳴らしている間 (LED の周り)
board: full
view: U1.LED U1.WS2812
parts:
  U1: tang-nano-20k @ b10 led=2 blink=0 rgb=green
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

| 音 | 計算 | 値 |
| --- | --- | --- |
| ピピピ | 46 875 ÷ (2 × 23) | 1 019 Hz |
| S1 の音 | 46 875 ÷ (2 × 53) | 442.2 Hz (8-28 と同じ) |
| ピピピの 1 区切り | 4 688 ÷ 46 875 | 0.10001 秒 (0.1 秒より 10.7 µs (マイクロ秒) 長い) |

音の大きさは 8-28 と同じ (振幅 2048、8 Ω で約 6 mW)。

## シミュレーションでの確かめ

テストベンチ (`sim/29-beep-button-tb.v`) は、受け手と同じ読み方で I2S を読み、音の出ている区間 (0 でない値が続く間) を 1 行ずつ出す。
0〜0.7 秒は何も押さず、0.8〜1.0 秒は S1、1.1 秒から 10 ms だけ S2 を押す。27 MHz で 1.8 秒ぶんシミュレーションするので、40 秒ほどかかる。

```bash
# WSL2 の bash (sim のフォルダで)
iverilog -g2012 -s tb_button -o tb 29-beep-button-tb.v 29-beep-button-top.v 29-level-meter.v \
    ../../15-tang-nano/sim/10-i2s-audio-i2s.v ../../07-serial/sim/12-ws2812.v
vvp tb
```

```text
  LED2 が点いた   0.0000 秒
  LED2 が消えた   0.1000 秒
鳴った区間 1:   0.0000〜  0.1001 秒 (長さ 0.1000 秒)、周波数  1019.0 Hz
  LED2 が点いた   0.2000 秒
  LED2 が消えた   0.3000 秒
鳴った区間 2:   0.2001〜  0.3001 秒 (長さ 0.1000 秒)、周波数  1019.0 Hz
  LED2 が点いた   0.4000 秒
  LED0 が消えた   0.5000 秒
  LED2 が消えた   0.5001 秒
鳴った区間 3:   0.4001〜  0.5001 秒 (長さ 0.1000 秒)、周波数  1019.0 Hz
  LED2 が点いた   0.8000 秒
  LED2 が消えた   1.0000 秒
  LED0 が点いた   1.0000 秒
鳴った区間 4:   0.8000〜  1.0000 秒 (長さ 0.2000 秒)、周波数   442.2 Hz
  LED2 が点いた   1.1100 秒
  LED2 が消えた   1.2100 秒
鳴った区間 5:   1.1100〜  1.2100 秒 (長さ 0.1000 秒)、周波数  1019.0 Hz
  LED2 が点いた   1.3100 秒
  LED2 が消えた   1.4100 秒
鳴った区間 6:   1.3101〜  1.4101 秒 (長さ 0.1000 秒)、周波数  1019.0 Hz
  LED2 が点いた   1.5100 秒
  LED0 が消えた   1.6100 秒
  LED2 が消えた   1.6100 秒
鳴った区間 7:   1.5101〜  1.6101 秒 (長さ 0.1000 秒)、周波数  1019.0 Hz
フレーム 84374、左右の違い 0、±2048 と 0 でない値 0、ほかの LED が点いたクロック 0、pa_en = 1
RGB LED の色の標本 (消・緑・黄系・赤): 2 84372 0 0、色の表の番号の最大 88、WS2812 へ送ったビットの 1 は 130800 回
```

- ピピピは 0.1 秒ずつ 3 回で、1 019 Hz。S1 の間だけ 442.2 Hz が鳴り、離すと止まる
- S2 を離した 1.11 秒から、ピピピがやり直しになる。押している 10 ms (1.10〜1.11 秒) は音も LED2 も止まっている
- LED2 の点いた・消えた時刻は、音の区間と 0.1 ms 以内でそろう (音は I2S で 1 標本遅れて届く)
- LED0 は 0.5 秒ごとに変わる。S2 を押すと点いた状態から数え直すので、1.11 秒の 0.5 秒後 (1.61 秒) に消える。ほかの LED (1・3・4・5) は点かない
- RGB LED は始めの 2 標本のほかはずっと緑。振幅 2048 は −24.1 dBFS (色の表の番号 88) で、黙っている間 (最長 0.3 秒) に 3.7 dB しか下がらないので、緑のまま消えない。WS2812 へは送り続けている

Verilator 5.053 の lint (`-Wall`) は、ファイル名とモジュール名の違い (DECLFILENAME) のほかは何も言わない。
合成・配置配線 (OSS CAD Suite 2026-12-20 の Yosys 0.72+34・nextpnr-himbaechel 0.11.1-218) の結果は次のとおり。
レベルメーターを足す前 (Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179) は、LUT4・ALU・DFF・IOB が 202・70・79・13、見積りが 207.13 MHz だった。

| 見る所 | 結果 |
| --- | --- |
| LUT4・ALU・DFF・IOB | 492・158・148・14 (色の表 128 語は LUT に入る) |
| ブロック RAM | 0 / 46 |
| 最高の周波数の見積り | 117.54 MHz (27 MHz で PASS。一番遅い道は WS2812 の送り手の中) |

## 見るべき値

| 項目 | 見るべき値 | 実機 (聞いて・見て書く) |
| --- | --- | --- |
| 書き込んだ直後 | ピピピと 3 回鳴って黙る。LED0 が点滅し、LED2 がピピピに合わせて 3 回点滅 | ピピピと鳴った (2026-12-19)。初めはガリガリという雑音が乗り、BCLK を FF から出すと消えた (15-10 の「i2s_tx.v」の注)。LED0 の点滅も見た (2026-12-19) |
| S1 を押している間 | 約 440 Hz が鳴り、LED2 が点く | 鳴った。雑音なし。ピピピより 1 オクターブ余り低く聞こえた (2026-12-19) |
| S1 を離す | 音と LED2 が止まる。LED0 は点滅を続ける | 止まった (2026-12-19) |
| S2 を押して離す | ピピピからやり直す | やり直した (2026-12-19) |
| RGB LED | 書き込むと緑に点き、ずっと緑 (振幅 2048 は −24 dBFS) | 未確認 |

## 出典

自作。ピンと部品の出典は 8-28、I2S の決まりは 15-10、WS2812 の送り方は 7-12 の出典と同じ。
レベルメーターの色の並び (下は緑、−18 dBFS あたりから黄、−6 dBFS より上は赤) はバーのメーター (OBS・Audacity)、下がる速さは PPM (20 dB を約 1.5 秒) にならった。
