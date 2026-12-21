---
book: fpga
chapter: 15
id: 15-1
title: 20K のボードの RGB LED (WS2812) を光らせる — 7-12 の回路を 27 MHz で
tier: 200
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-17
---

# 15-1 20K のボードの RGB LED (WS2812) を光らせる — 7-12 の回路を 27 MHz で

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator の lint を通し、PC のシミュレーションで色を読み戻し、
> Yosys・nextpnr・gowin_pack で Tang Nano 20K 向けの合成・配置配線・ビットストリーム作りまで通した。
> 書き込みと、LED の色は確かめていない。「見るべき値」は計算値とシミュレーションの値。

Tang Nano 20K のボードには、1 本の線で色を受ける RGB LED (WS2812) が 1 個載っていて、FPGA の **79 番ピン**につながっている。
7-12 では Tang Nano 9K に WS2812B と 74HCT125 をブレッドボードで足したが、20K では**何も足さずに**同じ送信の回路を試せる。

- 送信の回路 `ws2812_tx` は 7-12 のものを**変えずに**使う。20K の発振器も 9K と同じ 27 MHz なので、`parameter` も既定のままでよい
- 新しく書くのは最上位だけ。7-12 は赤・緑・青の 3 色を切り替えた。この題は**色をなめらかに 1 周させる** (赤 → 黄 → 緑 → 水色 → 青 → 紫 → 赤)
- ボタンの向きが 9K と逆 (20K は押すと 1) なので、リセットの NOT が要らない (8-25)

Analog Discovery 3 は入れない (ボードの上の LED だけで動き、ヘッダから外へ出す線が要らない)。実体配線図は、ボードを電池で動かす配線 (図2) だけを描く。

## タイミング

`ws2812_tx` が作る時間は 7-12 と同じ。27 MHz の 1 クロックは 37.04 ns。

| 記号 | 意味 | WS2812B のデータシートの値 | クロック数 | 時間 | 真ん中からの差 |
| --- | --- | --- | --- | --- | --- |
| T0H | 0 のときの 1 の時間 | 0.40 µs (マイクロ秒) ± 150 ns | 11 | 407 ns | +7 ns |
| T1H | 1 のときの 1 の時間 | 0.80 µs ± 150 ns | 22 | 815 ns | +15 ns |
| T0L | 0 のときの 0 の時間 | 0.85 µs ± 150 ns | 23 | 852 ns | +2 ns |
| T1L | 1 のときの 0 の時間 | 0.45 µs ± 150 ns | 12 | 444 ns | −6 ns |
| 1 ビット | T0H + T0L、T1H + T1L | 1.25 µs ± 600 ns | 34 | 1259 ns | +9 ns |
| RES | 色を確定させる 0 の時間 | 50 µs 以上 | 8100 | 300 µs | — |

**20K のボードの LED の型番は確かめていない** (Sipeed の例の名前は `ws2812`)。表のデータシートの値は 7-12 と同じ WS2812B のもの。
WS2812 の仲間は型番で時間の決まりが少し違うので、色が出なければ、まずボードの LED の型番と資料を確かめる。

LED の電源の電圧と、FPGA の 3.3 V の出力で LED の入力の 1 に足りるかも確かめていない。
Sipeed の例は 79 番ピンから直に送っているので、この題も間に何も入れない。

## 色を回す

色は 2 つの数で決める。**区間** (`seg`、0〜5) と、**区間の中の位置** (`lvl`、0〜30)。
1 つの区間では、3 色のうち 1 色だけが 1 段ずつ上がるか下がり、残りの 2 色は 31 か 0 で止まっている。

| 区間 | 色の移り | 赤 | 緑 | 青 |
| --- | --- | --- | --- | --- |
| 0 | 赤 → 黄 | 31 | 上がる | 0 |
| 1 | 黄 → 緑 | 下がる | 31 | 0 |
| 2 | 緑 → 水色 | 0 | 31 | 上がる |
| 3 | 水色 → 青 | 0 | 下がる | 31 |
| 4 | 青 → 紫 | 上がる | 0 | 31 |
| 5 | 紫 → 赤 | 31 | 0 | 下がる |

- 上がる色は `lvl`、下がる色は `31 − lvl`。区間の最後 (`lvl` = 30) の次は、次の区間の 0 段めに移る。そこが前の区間の行き先の色になる
- 1 周は 6 × 31 = 186 段。1 段を 435 484 クロック (16.129 ms) にすると、1 周が 3.000 s
- 明るさは最大 31 (255 の約 1/8)。ボードの LED は目の近くで見るので、暗くしてある。3 色の和は 31〜62 の間を動く

## Verilog

`ws2812_tx` は 7-12 の原本 (`06-fpga/07-serial/sim/12-ws2812.v`) をそのまま使う (ここには写さない)。最上位の `top.v` を新しく書く。

```verilog
// Tang Nano 20K の最上位。ボードの WS2812 (79 番ピン) の色を、赤 → 黄 → 緑 → 水色 → 青 → 紫 → 赤となめらかに回す。
// 送るのは 7-12 の ws2812_tx (変えていない)。色は 6 つの区間 (seg) と、区間の中の 31 段 (lvl) で決める
module top #(
    parameter STEP = 435_484           // 1 段のクロック数 (27 MHz で 16.129 ms。6 × 31 段で 3 秒)
) (
    input  clk,                        // 4 番ピン。ボードの 27 MHz
    input  rst,                        // 88 番ピン。ボタン S1 (押すと 1)
    input  hold,                       // 87 番ピン。ボタン S2 (押すと 1)。押している間は色を止める
    output din                         // 79 番ピン。ボードの WS2812 の DIN
);
    localparam integer W = $clog2(STEP);
    reg  [W-1:0] tcnt;
    reg  [2:0]   seg;                  // 0〜5。どの 2 色の間にいるか
    reg  [4:0]   lvl;                  // 0〜30。区間の中の位置
    reg          start;
    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial begin tcnt = {W{1'b0}}; seg = 3'd0; lvl = 5'd0; start = 1'b0; end
    wire         busy;

    // 上がる色は lvl、下がる色は 31 - lvl、止まっている色は 31 か 0 (明るさは 255 の約 1/8 まで)
    wire [7:0] up   = {3'b000, lvl};
    wire [7:0] down = {3'b000, 5'd31 - lvl};
    reg  [7:0] r, g, b;
    always @(*)
        case (seg)
            3'd0:    begin r = 8'd31; g = up;    b = 8'd0;  end   // 赤 → 黄
            3'd1:    begin r = down;  g = 8'd31; b = 8'd0;  end   // 黄 → 緑
            3'd2:    begin r = 8'd0;  g = 8'd31; b = up;    end   // 緑 → 水色
            3'd3:    begin r = 8'd0;  g = down;  b = 8'd31; end   // 水色 → 青
            3'd4:    begin r = up;    g = 8'd0;  b = 8'd31; end   // 青 → 紫
            default: begin r = 8'd31; g = 8'd0;  b = down;  end   // 紫 → 赤
        endcase

    /* verilator lint_off PINCONNECTEMPTY */
    ws2812_tx u_tx (.clk(clk), .rst(rst), .start(start), .grb({g, r, b}), .dout(din), .busy(busy), .done());
    /* verilator lint_on PINCONNECTEMPTY */

    always @(posedge clk)
        if (rst) begin
            tcnt <= {W{1'b0}}; seg <= 3'd0; lvl <= 5'd0; start <= 1'b0;
        end else begin
            start <= !busy && !start;              // 送り終えたら今の色を送り直す (約 331 µs ごと)
            if (hold)
                tcnt <= {W{1'b0}};
            else if (tcnt == STEP[W-1:0] - 1'b1) begin
                tcnt <= {W{1'b0}};
                if (lvl == 5'd30) begin            // 31 段めで次の区間へ (次の区間の 0 段めが、この区間の終わりの色)
                    lvl <= 5'd0;
                    seg <= (seg == 3'd5) ? 3'd0 : seg + 3'd1;
                end else
                    lvl <= lvl + 5'd1;
            end else
                tcnt <= tcnt + 1'b1;
        end
endmodule
```

- WS2812 が受ける順は緑・赤・青なので、`{g, r, b}` の順に連結して渡す
- 色は 16 ms に 1 回しか変わらないが、送るのは約 331 µs ごと。同じ色を 48 回ほど送り直していることになる。1 回の送りが雑音で崩れても、次の送りで直る
- S2 を押している間は `tcnt` を 0 に留めるので、色がそこで止まる。見たい色で止めて、3 色の値を数えられる

制約ファイル `top.cst`。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "hold" 87;
IO_PORT "hold" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "din" 79;
IO_PORT "din" IO_TYPE=LVCMOS33 DRIVE=8;
```

4 番 (クロック)・88 番と 87 番 (ボタン、`PULL_MODE=DOWN`)・79 番 (WS2812) は、Sipeed の例 (TangNano-20K-example の `led`・`hdmi`・`ws2812` の `.cst`) と同じ番号。

## 動かす (シミュレーション)

テストベンチ (`sim/01-ws2812-onboard-tb.v`) は 7-12 と同じ読み方で、`din` の 1 の幅が 0.6 µs より長ければ 1 と読んで 24 ビットに戻す。
1 段を `STEP = 10000` クロック (370 µs) に縮めて 1 周を通し、途中の 20 ms から 5 ms の間 `hold` を 1 にする。

```bash
# WSL2 の bash
iverilog -g2012 -s tb_ws2812_onboard -o tb 01-ws2812-onboard-tb.v 01-ws2812-onboard-top.v 12-ws2812.v
vvp tb
```

```text
色   0 番目: G R B = 00 1f 00 (0.030 ms)
色   1 番目: G R B = 01 1f 00 (0.690 ms)
色   2 番目: G R B = 02 1f 00 (1.021 ms)
色  31 番目: G R B = 1f 1f 00 (11.590 ms)
色  62 番目: G R B = 1f 00 00 (28.436 ms)
色  93 番目: G R B = 1f 00 1f (39.997 ms)
色 124 番目: G R B = 00 00 1f (51.558 ms)
色 155 番目: G R B = 00 1f 1f (63.118 ms)
色 186 番目: G R B = 00 1f 00 (74.348 ms)
0 の 1 の幅 407.4〜407.4 ns、1 の 1 の幅 814.8〜814.8 ns、ビットの周期 1259.3〜1259.3 ns、リセットの 0 は最短 300.53 us
フレームの数 234、色の数 194、1 段が 1 でなかった回数 0、hold の間に変わった回数 0、3 色の和 31〜62
```

- 31 番目ごとに、赤 → 黄 (G・R とも 0x1f) → 緑 → 水色 → 青 → 紫と角を通り、186 番目で赤に戻る
- 隣り合う色の差は、どこでも 3 色のうち 1 色が 1 だけ (区間の境目も同じ)
- `hold` が 1 の 5 ms の間、色は変わらなかった。62 番目の時刻が 31 段ぶん (11.5 ms) より 5 ms 遅いのはそのため
- 時刻は読み終えたフレームの終わり。色が変わってから次のフレームが出るまで、最大 331 µs 待つ

## 合成・配置配線

8-25 の 20K の打ち方で 3 手を通した (書き込みは未実行)。

```bash
# WSL2 の bash
yosys -p "read_verilog top.v 12-ws2812.v; synth_gowin -family gw2a -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

| 見る所 | 結果 (Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179) |
| --- | --- |
| LUT (LUT1〜4) | 128 |
| MUX2_LUT5〜8 | 27 |
| ALU | 42 |
| FF (DFFR・DFFRE) | 72 |
| nextpnr の LUT4 | 174 / 20,736 |
| nextpnr の IOB | 4 / 66 |
| nextpnr の最高の周波数の見積り | 215.89 MHz (27 MHz で PASS) |
| `top.fs` の大きさ | 4,618,824 バイト |

20,736 個の LUT の 1 % に満たない。最高の周波数の見積りは配置のたびに動く。

## 見えるはずの波形

シミュレーションの最初のフレーム (赤。G 0x00・R 0x1f・B 0x00) の変わり目を写した。最初の立ち上がりを 0 s とした。
**これは測る画面ではない。** 79 番ピンはヘッダの並び 27 にも出ている (Sipeed のピン配置図の `2812_DIN`) が、実機で測っていないので、AD3 をつなぐ図にしていない。
図の枠は、7-12 の Logic の設定 (4 µs/div、100 MS/s) に合わせてある。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/logic/01-ws2812-onboard.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図1 赤 (G 0x00・R 0x1f・B 0x00) の 24 ビット。12〜16 ビット目の 5 個が長い 1
device: ad3
time: 4us/div
start: -1us
sample: 100MHz
signals:
  din: dio0 edges -1us=0 0s=1 407.4ns=0 1259.3ns=1 1666.7ns=0 2518.5ns=1 2925.9ns=0 3777.8ns=1 4185.2ns=0 5037ns=1 5444.4ns=0 6296.3ns=1 6703.7ns=0 7555.6ns=1 7963ns=0 8814.8ns=1 9222.2ns=0 10074.1ns=1 10481.5ns=0 11333.3ns=1 11740.7ns=0 12592.6ns=1 13000ns=0 13851.9ns=1 14666.7ns=0 15111.1ns=1 15925.9ns=0 16370.4ns=1 17185.2ns=0 17629.6ns=1 18444.4ns=0 18888.9ns=1 19703.7ns=0 20148.1ns=1 20555.6ns=0 21407.4ns=1 21814.8ns=0 22666.7ns=1 23074.1ns=0 23925.9ns=1 24333.3ns=0 25185.2ns=1 25592.6ns=0 26444.4ns=1 26851.9ns=0 27703.7ns=1 28111.1ns=0 28963ns=1 29370.4ns=0
cursors: [14259.3ns, 15518.5ns]
trigger: din rising at 0s
```

</details>

- 24 個の立ち上がりが 1259.3 ns ごとに並ぶ。R の 0x1f = 0001 1111 の下 5 ビットに当たる 12〜16 番目だけが 815 ns の長い 1
- X1 と X2 は 12 番目と 13 番目のビットの 1 の中。ΔX (Δ はデルタ) が 1 ビットの 1259.3 ns、1/ΔX が 794 kHz

## 電池で動かす

図2 は、書き込んだあとの Tang Nano 20K を単 3 電池 3 本 (4.5 V) で動かす配線。LED はボードの上にあるので、ほかに線は要らない。
図の RGB LED は、図1 と同じ赤のときを描いた (実物は色が回る。値は 31 に抑えてあるので、図より暗い)。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/breadboard/01-ws2812-onboard.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 Tang Nano 20K を単 3 電池 3 本で動かす
board: full
parts:
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  U1: tang-nano-20k @ b10 rgb=red
  W1:
    type: usb-cable
    from: U1.USB
  D1: schottky c1 c5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
```

</details>

- 電池の + は 1 列 (`a1`) へ入れ、ショットキーダイオード D<sub>1</sub> (1N5819。`c1` がアノード、帯の側のカソードが `c5`) を通して
  上の + レール (`a5` から) へ。+ レールからボードの `5V` (並び 40、10 列) へ赤の線を下ろす。
  電池の − は上の − レールへ、ボードの `GND` (並び 39、11 列) も − レールへ
- **D<sub>1</sub> は、USB のケーブルと電池を同時につないだとき、USB の 5 V が電池へ流れ込むのを止める** (01-circuits 11-11 で Pico 2 の VSYS に入れたのと同じ考え)。
  電池の 4.5 V は D<sub>1</sub> で 0.3 V ほど下がり、`5V` には約 4.2 V が入る (計算値)。USB をつなぐと USB の 5 V のほうが高いので、ボードは USB から電気を取る
- ボードは 10 列から挿し、左の 1〜9 列を電池と D<sub>1</sub> に空ける。USB-C のケーブルは書き込みのとき (図の左) だけ要る
- **`5V` のピンから入れた電気でボードが動くか、4.2 V でボードの中の電源 (3.3 V ほか) が出るかは確かめていない** (ボードの回路図を読めていない)。
  動かないときは、ニッケル水素電池 4 本 (4.8 V) に替えるか、USB-C から給電する
- ブレッドボードを流れるのはボードの電流 (100 mA 前後の見込み。測っていない) だけで、板の範囲 (1 穴 200 mA・全体 500 mA) に収まる

## 見るべき値

計算値とシミュレーションの値。実機で確かめていない。

| 項目 | 見るべき値 | 実機 (見て書く) |
| --- | --- | --- |
| LED の色 | 赤 → 黄 → 緑 → 水色 → 青 → 紫 → 赤と、切れ目なく移る | |
| 1 周の時間 | 3.000 s (186 段 × 435 484 クロック。時計で 10 周を計って 30 s) | |
| S2 を押している間 | 色が止まる。離すと続きから動く | |
| S1 を押して離す | 離すと赤から始まる (押している間は送らない) | |
| T0H・T1H・ビットの周期 | 407 ns・815 ns・1259 ns | — |
| リセットの 0 | 300 µs 以上 (シミュレーションの最短は 300.53 µs) | — |

S1 を押している間、`ws2812_tx` は何も送らない。WS2812 は最後に受けた色を保つので、LED は直前の色のまま光り続ける見込み (未確認)。
離したあと赤から始まることで、リセットが効いたと分かる。

## シミュレーションでの確かめ

Verilator 5.042 (lint)・Icarus Verilog 12.0 (試験)・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29) で、
`sim/01-ws2812-onboard-top.v`・`sim/01-ws2812-onboard.cst`・`sim/01-ws2812-onboard-tb.v` と 7-12 の `sim/12-ws2812.v` を通した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`、`top`) | 警告 0 件 | 0 件 | 合った |
| T0H・T1H・周期 | 407.4・814.8・1259.3 ns | 同じ | 合った |
| リセットの 0 の最短 | 300.53 µs | 300.53 µs | 合った |
| 角の色 (31 番目ごと) | 黄・緑・水色・青・紫・赤 | G R B = 1f1f00・1f0000・1f001f・00001f・001f1f・001f00 | 合った |
| 隣の色との差 | 1 色が 1 だけ | 1 でなかった回数 0 | 合った |
| `hold` の間 | 変わらない | 変わった回数 0 | 合った |
| 3 色の和 | 31〜62 | 31〜62 | 合った |
| 合成 | LUT 128・MUX 27・ALU 42・FF 72 | 同じ | 合った |
| 配置配線 | LUT4 174・IOB 4・215.89 MHz | 同じ (周波数は配置のたびに動く) | 合った |
| ビットストリーム | 4,618,824 バイト | 同じ | 合った |

確かめていない事: 書き込み、LED の色と明るさ、ボードの LED の型番・電源の電圧・入力の 1 の電圧、ヘッダの並び 27 (79 番ピン) で見た波形。
1 周 3.000 s は `STEP` の既定の値からの計算値で、シミュレーションは `STEP` を縮めて回した。

## 出典

自作。`ws2812_tx` は 7-12 の原本。

- 79 番ピン (WS2812)・4 番 (クロック)・88 番と 87 番 (ボタン): Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の
  [`ws2812/src/ws2812.cst`](https://github.com/sipeed/TangNano-20K-example/blob/main/ws2812/src/ws2812.cst)・`led/blink_leds/src/blink_leds.cst`・`hdmi/src/hdmi.cst`
- ボードの仕様・79 番ピンのヘッダの位置 (ピン配置図): Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- WS2812B のタイミング・GRB の順: Worldsemi の [WS2812B データシート](https://cdn-shop.adafruit.com/datasheets/WS2812B.pdf) (Adafruit の写し)
- 20K の打ち方 (`--device`・`family=GW2A-18C`): [Apicula](https://github.com/YosysHQ/apicula) の `examples/Makefile`
