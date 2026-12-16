---
book: fpga
chapter: 15
id: 15-9
title: 20K のクロック生成 IC (MS5351) で周波数を変え、FPGA の中で数える
tier: 200
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-16
---

# 15-9 20K のクロック生成 IC (MS5351) で周波数を変え、FPGA の中で数える

> [!WARNING]
> **実機で確かめたのは、シリアルの読みと、LED の点滅の見た目まで。** 2026-12-15 に手元の Tang Nano 20K (V3923) へ書き込み、端末から周波数を変えて、シリアルに出る数を読んだ。LED は 2026-12-16 に目で見た。
> `top_mon` の LED の点滅の時間を計ること、AD3 での測定、電池での動作はまだ確かめていない (値は計算値)。

Tang Nano 20K には、27 MHz の水晶のほかに、**周波数を PC から変えられるクロック**が 3 本ある。
作っているのはクロック生成 IC の MS5351 で、設定はボードの書き込みの石 (BL616) の端末から打つ。**FPGA を書き直さずに、回路へ入るクロックを変えられる。**

この題では、MS5351 の出力の 1 本 (CLK1、FPGA の 11 番ピン) を FPGA の中の**周波数カウンタ**で数え、
ボードの USB シリアル (8-26) で PC へ送る。基準は 27 MHz の水晶。
その前に、分周したクロックでボードの LED を点滅させ、端末で打った設定が効いているかを目で確かめる。
同じ回路は、数えた周波数を 3 秒に 1 回シリアルへも送る。Analog Discovery 3 (AD3) があれば、波をオシロで見る (「LED・シリアル・AD3 で確かめる」)。

新しい原理は 2 つ。

1. **無関係な 2 つのクロックの間で、数を受け渡す方法。** 数える側は MS5351 のクロックで動き、1 秒を計る側は水晶で動く。
   またぐ信号を 1 ビットに絞り、多ビットの数は止まってから読む (9-7・9-8 の続き)
2. **±1 カウントの誤差。** 1 秒の窓の端と、数える波の端は揃っていない。数は 1 だけ動く

周波数カウンタの側は、ボードの上の配線だけで動き、読むのは PC の端末に出る数なので、AD3 は使わない。

## MS5351 を設定する

Sipeed の wiki (Tang Nano 20K の Unbox の頁) の手順。`-s` の付く命令のほかは、手元の 20K で通った。

1. PC の端末でボードのシリアルポートを開く (115 200 bps。8-26)
2. `Ctrl+x`、`Ctrl+c` と打ち、Enter を押す。`TangNano20K />` と出たら BL616 の端末に入っている。
   VS Code の Serial Monitor では `^x` と打っても文字として送られるので、16 進で `18`、`03`、`03` と送る ([おまけ](09-ms5351-clock/README.md) の 1)
3. 次の命令を打つ

| 命令 | すること |
| --- | --- |
| `pll_clk O1=50M` | CLK1 に 50 MHz を出す |
| `pll_clk` | 今の設定を見る (`[EN]` は出ている、`[DIS]` は止めてある) |
| `pll_clk O1` | CLK1 を止める |
| `pll` | 分周の比まで含めた設定を見る・変える ([おまけ](09-ms5351-clock/README.md) の 2) |
| `pll_clk -s` | 設定を保存する (`pll_clk O2=100M -s` のように、設定と一緒にも書ける) |
| `choose uart` | BL616 の端末から、FPGA の UART とつながる状態へ戻る |

| MS5351 の出力 | 命令の名前 | FPGA のピン |
| --- | --- | --- |
| CLK0 | `O0` | 10 番 |
| CLK1 | `O1` | 11 番 |
| CLK2 | `O2` | 13 番 |

- CLK1 と `O1` の組は、wiki が「CLK1 に 50 M を出す」として `pll_clk O1=50M` を挙げているので確か。`O0` が CLK0、`O2` が CLK2 に当たることは、実機で数えて確かめた
- `pll_clk` が受けるのは整数 (`25M`・`12345K` など)。表示は 4K〜133M だが、実機では 500K〜133M が通り、100K 以下と 200M は断られた
- 買ったときのボードには、Sipeed の書いた回路 (LiteX の端末) が入っている。手元の 20K では、`pll` の表示は 3 本とも `[DIS]` (止めてある) だった

## 2 つのクロックをまたぐ

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/plantuml/09-ms5351-clock.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 またぐのは 1 ビットの反転が 2 本。数 (32 ビット) は止まってから読む

rectangle "基準の側 (clk、27 MHz の水晶)" as REF #E8F0FE {
  rectangle "ゲート\n27 000 000 クロックごとに\ngate_tgl を反転" as GATE
  rectangle "受け取り\ndone_tgl の変わり目で\nxlatch を value に写す" as CAP
  rectangle "10 進にして\nUART で送る" as DEC
}
rectangle "測る側 (clk_x、MS5351 の CLK1)" as X #FFF8E1 {
  rectangle "2 段で受ける\n変わり目 = ゲートの境目" as SYNC
  rectangle "xcnt で立ち上がりを数える\n境目で xlatch に控え、\ndone_tgl を反転" as CNT
}

GATE -right-> SYNC : gate_tgl (1 ビット)
SYNC -down-> CNT : 境目
GATE -[hidden]down-> CAP
CNT -left-> CAP : done_tgl (1 ビット)
CNT -left-> CAP : xlatch (32 ビット。\n次の境目まで動かない)
CAP -down-> DEC : value・valid
@enduml
```

</details>

- **基準の側**は、27 000 000 クロック (1 秒) ごとに `gate_tgl` を反転する。パルスではなく反転にするのは、測る側のクロックが遅くても見落とさないため (9-7)
- **測る側**は、`gate_tgl` をフリップフロップ 2 段で受け (9-2)、値が変わったクロックを**ゲートの境目**とする。境目で、それまでの数 `xcnt` を `xlatch` に控え、`xcnt` を 1 に戻す。同時に `done_tgl` を反転して、控えたことを基準の側へ知らせる
- **基準の側**は、`done_tgl` を 2 段で受け、変わり目で `xlatch` を `value` に写す。`xlatch` が次に変わるのは 1 秒後の境目なので、
  読むときには 32 本とも止まっている。**多ビットの数を、動いている最中に別のクロックで読まない**のが要点 (読むと、ビットごとに新旧が混ざる。9-8)
- 境目は測る側のクロックで決まる。2 段で受ける遅れ (測る側の 2〜3 クロック) は、窓の始まりと終わりの両方に同じだけ掛かるので、窓の長さには残らない

### ±1 カウントの誤差

窓の長さは 1 秒でも、窓の端が測る波のどこに来るかは決まっていない。窓に入る立ち上がりの数は、
周波数が f [Hz] なら f を切り捨てた数か、それより 1 多い数になる。**1 秒のゲートなら、読みは ±1 Hz 動く。**

- 50 MHz を測るとき、±1 Hz は ±0.02 ppm。水晶のずれ (ふつう数十 ppm。このボードの値は確かめていない) よりずっと小さい
- 1 kHz を測るとき、±1 Hz は ±0.1 %。低い周波数は、この数え方では粗くなる。周期のほうを基準のクロックで数える (01-circuits 0-9)
- 読みを何回か平均すると、端数が見える。シミュレーションでは 12 345 679 Hz 相当の波で、24 691 と 24 692 が 25 回と 13 回出た (平均 24 691.34、真の値 24 691.36)
- **読みが正しいのは、基準の 27 MHz が正しい分だけ。** 水晶が +20 ppm ずれていれば、窓が 20 ppm 短くなり、読みは 20 ppm 小さく出る

## Verilog

### fcount.v — ゲートと数える所

```verilog
// 周波数カウンタ。基準のクロック clk で GATE クロックぶんの窓 (ゲート) を作り、その間に測る側のクロック clk_x が
// 何回立ち上がったかを数える。2 つのクロックは無関係なので、またぐ信号は 1 ビットの「反転」だけにして 2 段で受ける (9-7)。
// 数えた値 (多ビット) は、変わってから十分あとで読む (9-8 のグレイコードを使わずに済む形)
module fcount #(
    parameter GATE = 27_000_000        // ゲートのクロック数 (27 MHz で 1 秒。数えた値がそのまま Hz)
) (
    input             clk,             // 基準。ボードの 27 MHz
    input             rst,
    input             clk_x,           // 測る側
    output reg [31:0] value,           // 直前のゲートで数えた数
    output reg        valid            // value を更新したクロックだけ 1 (ゲートごとに 1 回)
);
    localparam integer W = $clog2(GATE);

    // --- 基準の側: GATE クロックごとに gate_tgl を反転する ---
    reg [W-1:0] gcnt;
    reg         gate_tgl;
    wire        tick = (gcnt == GATE[W-1:0] - 1'b1);
    always @(posedge clk)
        if (rst) begin
            gcnt <= {W{1'b0}}; gate_tgl <= 1'b0;
        end else if (tick) begin
            gcnt <= {W{1'b0}}; gate_tgl <= ~gate_tgl;
        end else
            gcnt <= gcnt + 1'b1;

    // --- 測る側: gate_tgl を 2 段で受け、変わり目で数を控えて数え直す ---
    reg [2:0]  gx;                     // gx[1] が 2 段めの出力、gx[2] は 1 クロック前の値
    reg [31:0] xcnt, xlatch;
    reg        done_tgl;
    initial begin gx = 3'b000; xcnt = 32'd0; xlatch = 32'd0; done_tgl = 1'b0; end
    always @(posedge clk_x) begin
        gx <= {gx[1:0], gate_tgl};
        if (gx[2] != gx[1]) begin      // ゲートの境目
            xlatch   <= xcnt;
            xcnt     <= 32'd1;         // 境目のクロックを次のゲートの 1 回めに数える
            done_tgl <= ~done_tgl;
        end else
            xcnt <= xcnt + 32'd1;
    end

    // --- 基準の側へ戻す: done_tgl を 2 段で受ける。xlatch は次の境目 (1 ゲート後) まで動かない ---
    reg [2:0] dx;
    reg       fresh;                   // このゲートの間に測る側から答えが来た
    always @(posedge clk)
        if (rst) begin
            dx <= 3'b000; fresh <= 1'b0; value <= 32'd0; valid <= 1'b0;
        end else begin
            dx    <= {dx[1:0], done_tgl};
            valid <= 1'b0;
            if (dx[2] != dx[1]) begin
                value <= xlatch;
                fresh <= 1'b1;
            end
            // ゲートの真ん中で報告する。答えが来ていなければ clk_x は止まっているので 0 にする
            if (gcnt == GATE[W-1:0] / 2) begin
                if (!fresh) value <= 32'd0;
                valid <= 1'b1;
                fresh <= 1'b0;
            end
        end
endmodule
```

- 測る側にはリセットを入れていない。`clk_x` が止まっていると、同期のリセットは効かないからである。初期値は `initial` で与える (2-18。Gowin の FPGA では書き込んだ直後の値になる)
- `clk_x` が止まっていると `done_tgl` が来ない。そこでゲートの真ん中で `fresh` を見て、来ていなければ 0 を報告する
- 書き込んだ直後と、周波数を変えた直後の 1・2 行めは、窓が 1 秒に満たない数なので捨てる

### dec_tx.v — 10 進にして送る

32 ビットの数を 10 桁の 10 進にして、`0050000000` と改行を送る。変換は「各桁が 5 以上なら 3 を足し、全体を 1 ビット左へ送る」を 32 回くり返す方法で、
割り算を使わない。送信は 7-1 の `uart_tx` (27 MHz・115 200 bps。8-26)。全文は `sim/09-ms5351-clock-dec.v` にある。

```verilog
    // 各桁が 5 以上なら 3 を足す (左へ送ると 10 以上になる桁を、先に繰り上がる形にしておく)
    function [39:0] add3(input [39:0] d);
        integer k;
        begin
            add3 = d;
            for (k = 0; k < 10; k = k + 1)
                if (d[4*k +: 4] >= 4'd5) add3[4*k +: 4] = d[4*k +: 4] + 4'd3;
        end
    endfunction
```

5 を 2 倍すると 10 で、4 ビットの桁からあふれずに 1010 になってしまう。先に 3 を足して 8 にしておくと、左へ送ったとき 1 0000 になり、上の桁へ 1 が繰り上がって下の桁が 0 になる。

### top.v — Tang Nano 20K に載せる最上位

```verilog
// Tang Nano 20K の最上位。MS5351 の出力 CLK1 (11 番ピン) の周波数を、27 MHz の水晶を基準に 1 秒ごとに数え、
// ボードの USB シリアルへ 10 進 10 桁で送る
module top #(
    parameter GATE = 27_000_000
) (
    input  clk,                        // 4 番ピン。ボードの 27 MHz (基準)
    input  rst,                        // 88 番ピン。ボタン S1 (押すと 1)
    input  clk_x,                      // 11 番ピン。MS5351 の CLK1 (測る側)
    output txd,                        // 69 番ピン。FPGA → PC (ボードの USB シリアル)
    output led_n                       // 15 番ピン。ボードの LED (0 で点く)。報告のたびに反転
);
    // 書き込んだ直後の 8 クロックは、S1 を押さなくてもリセットする (無いと実機では 1 行も出なかった)
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk) if (!por[3]) por <= por + 1'b1;
    wire rst_i = rst || !por[3];

    wire [31:0] value;
    wire        valid, busy;
    reg         led;

    fcount #(.GATE(GATE)) u_cnt (.clk(clk), .rst(rst_i), .clk_x(clk_x), .value(value), .valid(valid));
    dec_tx u_dec (.clk(clk), .rst(rst_i), .value(value), .start(valid), .txd(txd), .busy(busy));

    always @(posedge clk)
        if (rst_i)        led <= 1'b0;
        else if (valid) led <= ~led;
    assign led_n = ~led;

    wire unused = busy;
endmodule
```

制約ファイル `top.cst`。CLK0 か CLK2 を測るときは、`clk_x` の 11 を 10 か 13 に書き換える。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "clk_x" 11;
IO_PORT "clk_x" IO_TYPE=LVCMOS33 PULL_MODE=NONE;
IO_LOC "txd" 69;
IO_PORT "txd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "led_n" 15;
IO_PORT "led_n" IO_TYPE=LVCMOS33 DRIVE=8;
```

## 動かす (シミュレーション)

テストベンチ (`sim/09-ms5351-clock-tb.v`) は、ゲートを 54 000 クロック (2 ms) に縮めて、`txd` を 115 200 bps で読んで行に戻す。
数は 2 ms の間の立ち上がりの数なので、周波数 [Hz] は数 × 500。測る側のクロックは周期 `XPER_PS` (ps) で与える。

```bash
# WSL2 の bash
iverilog -g2012 -P tb_fcount.XPER_PS=20000 -s tb_fcount -o tb \
    09-ms5351-clock-tb.v 09-ms5351-clock-top.v 09-ms5351-clock-fcount.v 09-ms5351-clock-dec.v 01-uart-tx.v
vvp tb
```

```text
1 行め: 0000000000 (2.038 ms、LED = 1)
2 行め: 0000100016 (4.038 ms、LED = 0)
3 行め: 0000100000 (6.038 ms、LED = 1)
4 行め: 0000100000 (8.038 ms、LED = 0)
5 行め: 0000100000 (10.038 ms、LED = 1)
```

| 測る側の周期 (周波数) | 2 ms の窓で見込む数 | 3 行めからの読み |
| --- | --- | --- |
| 20 ns (50 MHz) | 100 000.0 | 100 000 |
| 10 ns (100 MHz) | 200 000.0 | 200 000 |
| 5 ns (200 MHz) | 400 000.0 | 400 000 |
| 3.333 ns (300.03 MHz) | 600 060.0 | 600 060 |
| 81 ns (12.345 679 MHz) | 24 691.36 | 24 691 と 24 692 (40 行のうち 25 回と 13 回) |
| 1 µs (マイクロ秒) (1 MHz) | 2 000.0 | 2 000 |
| 止める | 0 | 0 |

- 1 行めは答えがまだ来ていないので 0、2 行めは最初の窓が長い (書き込みの直後から数えている) ので多い。3 行めから正しい
- 割り切れる周波数では、2 つのクロックの位相の関係が毎回同じになり、読みが動かなかった。実機の 2 つの発振器は無関係なので、最後の桁が ±1 動く
- シミュレーションに遅れは無い。300 MHz が数えられたのは回路の理屈の上の話で、実機の上限は下の配置配線の見積りと入力のピンで決まる

## 合成・配置配線

```bash
# WSL2 の bash
yosys -p "read_verilog top.v fcount.v dec_tx.v uart_tx.v; synth_gowin -family gw2a -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

| 見る所 | 結果 (Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179) |
| --- | --- |
| nextpnr の LUT4・ALU・DFF・IOB | 530・216・248・5 |
| 最高の周波数の見積り (`clk`、基準の側) | 195.54 MHz (27 MHz で PASS) |
| 最高の周波数の見積り (`clk_x`、測る側) | 292.57 MHz |
| `top.fs` の大きさ | 4,618,824 バイト |

- 測る側で一番長い道は、32 ビットの `xcnt + 1` の桁上げ (8-15)。見積りは 292 MHz だが、**入力のピンがそこまで受けられるかは別の話** (未確認)。実機では、`pll_clk` の上限の 133 MHz まで数えられた
- `--freq 27` は両方のクロックを 27 MHz で確かめさせるだけ。`clk_x` に 100 MHz を入れるなら、見積りが 100 MHz を超えていることを自分で読む (9-9)
- 2 つのクロックの間の道 (`gate_tgl`・`done_tgl`・`xlatch`) は、道具が同じクロックと見なして確かめることがある。ここは 2 段で受ける作りで守っていて、報告の数は当てにしない (9-7)

## 電池で動かす

図2 は、書き込んだあとの Tang Nano 20K を単 3 電池 3 本 (4.5 V) で動かす配線。MS5351 の設定と数の読み取りは USB で PC から行うので、そのあいだは USB をつないだままにする (D<sub>1</sub> があるので電池をつないだままでもよい)。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/breadboard/09-ms5351-clock-1.svg)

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
  U1: tang-nano-20k @ b10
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

## LED・シリアル・AD3 で確かめる

MS5351 の 3 本の出力を 3 通りに出す。**LED とシリアルなら、ボードと USB のケーブルのほかに何も要らない。**

- **ボードの LED**: 2<sup>25</sup> (33 554 432) 分周。50 MHz なら 0.671 秒に 1 回点くので、目で数えられる。比べる相手に、27 MHz の水晶も同じ比で分周して 4 個めの LED に出す
- **シリアル**: 下の `fcount` を 3 本ぶん並べて 1 秒ずつ数え、3 秒に 1 回 `CLK0=0025000000 CLK1=0050000000 CLK2=0000000000` の形で送る。数はそのまま Hz
- **ヘッダの IO73・IO74・IO75**: 64 分周。AD3 のオシロで読む。**読みの 64 倍が MS5351 の周波数**で、50 MHz なら 781.25 kHz になる。
  分周するのは、MS5351 の出力がヘッダに出ていないのと、50 MHz はブレッドボード (3 MHz まで) で見るには速すぎるため

### 分周の回路

`sim/09-ms5351-clock-mon.v` の最上位 `top_mon` は、次の `divmon` を 4 本ぶん (MS5351 の 3 本と 27 MHz の水晶) 並べただけの回路。LED は 0 で点くので、`slow` を反転して出す。
これに `fcount` 3 個と、1 行の文字にして送る `mon_tx` (`sim/09-ms5351-clock-mon-tx.v`。10 進への直し方は `dec_tx` と同じ) が付く。

```verilog
// W ビットのカウンタ。ビット 5 は 64 分周、一番上のビットは 2 の W 乗の分周で、どちらも H と L が同じ長さの方形波になる
module divmon #(
    parameter W = 25
) (
    input  clk,
    output q64,
    output slow
);
    reg [W-1:0] cnt;
    initial cnt = {W{1'b0}};
    always @(posedge clk) cnt <= cnt + 1'b1;
    assign q64  = cnt[5];
    assign slow = cnt[W-1];
endmodule
```

| クロック | FPGA の入力 | LED (2<sup>25</sup> 分周) | 64 分周の出力 | ブレッドボードの穴 |
| --- | --- | --- | --- | --- |
| MS5351 の CLK0 | 10 番 | LED0 (15 番) | IO73 (ヘッダの並び 01) | i10 |
| MS5351 の CLK1 | 11 番 | LED1 (16 番) | IO74 (ヘッダの並び 02) | i11 |
| MS5351 の CLK2 | 13 番 | LED2 (17 番) | IO75 (ヘッダの並び 03) | i12 |
| 27 MHz の水晶 | 4 番 | LED3 (18 番) | なし | なし |

LED0〜LED5 は、部品面を上、USB 端子を左にして見ると、左下の S1 ボタンの右に**左から番号の順**で並んでいる (基板の版は V3923。版は裏面に印刷してある)。
どれも +3.3 V から 510 Ω を通ってピンにつながるので、ピンが 0 のときに点く。LED4 (19 番) と LED5 (20 番) は使わない。

```bash
# WSL2 の bash (06-fpga/15-tang-nano/sim で)
yosys -p "read_verilog 09-ms5351-clock-mon.v 09-ms5351-clock-mon-tx.v 09-ms5351-clock-fcount.v ../../07-serial/sim/01-uart-tx.v; synth_gowin -family gw2a -top top_mon -json mon.json"
nextpnr-himbaechel --json mon.json --write mon-pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=09-ms5351-clock-mon.cst --freq 133
gowin_pack -d GW2A-18C -o mon.fs mon-pnr.json
openFPGALoader -b tangnano20k mon.fs
```

SRAM に書くので、USB を挿し直すと元の回路に戻る。

### 端末で打って、シリアルと LED で読む

`mon.fs` を書き込み、BL616 の端末に入る。FPGA の行と BL616 の端末は同じシリアルポートを分け合うので、**1 つ命令を打つたびに `choose uart` を打って FPGA の行を読み**、
次の命令の前に `18`、`03`、`03` (16 進) でまた端末に入る。書き込んだあとに行が出ないときも、端末の側になっているので `choose uart` を打つ。

LED は **10 回点くまでの時間**をストップウォッチで測る (点いた瞬間を 0 と数えて始め、10 で止める)。何も打たなくても 1.24 秒に 1 回点くのが 27 MHz の水晶 (LED3)。

時間を計らなくても、順 3 まで打ったところで 4 個を見比べれば分かる。**左から 2 番目 (LED1) が一番速く、3 番目 (LED2) だけ点滅しない。** 2026-12-16 に実機でこのとおりに見えた。

| 順 | 命令 | シリアルの行 (実機、2026-12-15) | LED (計算値) | AD3 (計算値) |
| --- | --- | --- | --- | --- |
| 1 | (打つ前) | 3 本とも `0000000000` | LED3 だけ点滅。10 回で 12.4 秒 | 変化なし |
| 2 | `pll_clk O0=25M` | `CLK0=0024999874` | LED0 が 10 回で 13.4 秒 | IO73 が 390.6 kHz |
| 3 | `pll_clk O1=50M` | `CLK1=0049999748` | LED1 が 10 回で 6.7 秒 | IO74 が 781.3 kHz |
| 4 | `pll D1@P0:32,0,1` | `CLK1=0000000000` | LED1 が止まる | IO74 が止まる |
| 5 | `pll O1@D1:0` | `CLK1=0024999874` | LED1 が 10 回で 13.4 秒 | IO74 が 390.6 kHz |
| 6 | `pll O1@D1:2` | `CLK1=0006249968` | LED1 が 3 回で 16.1 秒 | IO74 が 97.7 kHz |
| 7 | `pll_clk O2=100M` | `CLK2=0099999496` | LED2 が 10 回で 3.4 秒 | IO75 が 1.563 MHz |
| 8 | `pll_clk O1` | `CLK1=0000000000` | LED1 が止まる | IO74 が止まる |

- シリアルの最後の桁は ±1 動く。命令の直後の 1 行は、周波数が変わる途中の窓を数えた半端な数のことがある
- **LED から周波数を出す式**: f [MHz] = 33.55 × 点いた回数 ÷ 秒。手で押すストップウォッチの誤差を 0.2 秒とすると、10 回 (6.7 秒) で ±3 %。
  止まった LED は、点いたままのことも消えたままのこともある
- `pll` で作る周波数は **25 MHz × P ÷ D ÷ 2<sup>rdiv</sup>**。順 5・6 の読みがこの式と合う (25 × 32 ÷ 32 = 25 MHz、その 4 分の 1 で 6.25 MHz)
- **順 4 のとおり、D を変えると出力が止まる。** `pll` の表示は `[ EN]` のままなので見落としやすい。O をもう一度書くと、新しい周波数で出直す
- `pll O1@D1:2,0` のように `,0` まで書くと `invalid value 'num'` と出るが、設定は効いた。省けば出ない
- `-s` を付けない限り設定は保存されない。元に戻すには `pll_clk O0`・`pll_clk O1`・`pll_clk O2` で止める

AD3 を使わないときは、ここで「見るべき値」へ進んでよい。ここから「計器の設定」までは、AD3 をつなぐときの図と設定。

### 回路図 (AD3 で読むとき)

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/circuit/09-ms5351-clock.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図3 64 分周した CLK0・CLK1 を、IO73・IO74 から AD3 の 1+・2+ で見る
parts:
  AD:
    type: device
    at: 2,4.25
    label: AD3 Scope
    pins: [1+, 2+, 1-, 2-, GND]
    turn: mirror
  U1: tang-nano-20k 8,6
  G1: ground 4,5.5
  G2: ground 5.5,9.5
wires:
  - AD.1+ -- U1.IO73
  - AD.2+ -- U1.IO74
  - AD.1- -| 4,5.5
  - AD.2- -| 4,5.5
  - AD.GND -| 4,5.5
  - U1.GND20 -| 5.5,9.5
```

</details>

### 実体配線図 (AD3 で読むとき)

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/breadboard/09-ms5351-clock-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図4 20K の IO73・IO74 を AD3 のオシロへ。電源は PC の USB
board: half
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  AD:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1+, 2+, 1-, 2-, GND]
wires:
  - j29 -- -b29 black
  - AD.1+ -- i10 yellow
  - AD.2+ -- i11 blue
  - AD.1- -- -b15 black
  - AD.2- -- -b17 black
  - AD.GND -- -b19 black
```

</details>

- ボードは端末を使うあいだ PC につなぐので、電源は USB-C の 5 V だけでよい。電池 (図2) は要らない
- 下の − レールを GND にする。ボードの GND (並び 20、29 列) と、AD3 の 1−・2−・GND を入れる
- CLK2 を見るときは、2+ の線を i11 から i12 (IO75) へ移す
- IO73〜IO75 は 3.3 V。AD3 の V+ はつながない

### 計器の設定

| 項目 | 値 |
| --- | --- |
| Scope | 1+ = IO73、2+ = IO74。縦は両方 1 V/div |
| 時間軸 | 500 ns/div |
| トリガ | 2+ の立ち上がり、1.65 V |
| Measurements | 両方の Frequency と Maximum |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/scope/09-ms5351-clock.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図5 CLK0 = 25 MHz (CH1) と CLK1 = 50 MHz (CH2) を 64 分周した波
time: 500ns/div
trigger: ch2 rising 1.65V
ch1: {wave: square 390.625kHz 1.65V offset 1.65V, range: 1V/div, position: 0.5div}
ch2: {wave: square 781.25kHz 1.65V offset 1.65V, range: 1V/div, position: -3.5div}
measure: [freq, vmax]
```

</details>

図は理想の波形。CH1 と CH2 の位相の関係は決まっていない (実機では図と違ってよい)。

## 見るべき値

ここからは周波数カウンタ (`top.v`) の値。実機の値は 2026-12-15 に手元の 20K で読んだ。PC の端末 (`python3 -m serial.tools.miniterm <ポート> 115200`) に、1 秒に 1 行出る。

| 操作 | 見るべき行 | 実機 |
| --- | --- | --- |
| `pll_clk O1=50M` のあと `choose uart` | `0050000000` の前後。最後の桁が ±1 動く | `0049999747` と `0049999748` |
| `pll_clk O1=100M` | `0100000000` の前後 | `0099999491` と `0099999492` |
| `pll_clk O1` (止める) | `0000000000` | `0000000000` |
| ボードの LED0 (15 番) | 1 秒ごとに点いたり消えたりする (報告のしるし) | 1 秒ごとに点いたり消えたりした (2026-12-16 に目で見た) |
| 50 MHz からのずれ | 水晶と MS5351 のずれの差が出る (例: 読みが 50 000 500 なら +10 ppm) | −5.1 ppm |

- MS5351 の基準は 25 MHz で、FPGA の 27 MHz の水晶とは別の物 ([おまけ](09-ms5351-clock/README.md) の 3)。**読みに出るのは 2 つの発振のずれの差**で、
  25・50・100・133 MHz のどれでも −5 ppm 前後だった。どちらがどれだけずれているかは、この測り方では分からない

## シミュレーションでの確かめ

Verilator 5.042 (lint)・Icarus Verilog 12.0 (試験)・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29) で、
`sim/09-ms5351-clock-top.v`・`-fcount.v`・`-dec.v`・`.cst`・`-tb.v` と 7-1 の `sim/01-uart-tx.v` を通した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`、`top`) | 警告 0 件 | 0 件 | 合った |
| 50・100・200 MHz (3 行めから) | 100 000・200 000・400 000 | 同じ | 合った |
| 300.03 MHz・1 MHz | 600 060・2 000 | 同じ | 合った |
| 12.345 679 MHz (40 行) | 24 691 が 25 回、24 692 が 13 回 | 同じ (ほかに 1 行めの 0 と 2 行めの 24 697) | 合った |
| 止めたとき | 0 | 0 が続く | 合った |
| 行の形 | 10 桁と改行 | 10 桁・CR・LF | 合った |
| 配置配線 | LUT4 530・ALU 216・DFF 248・IOB 5、195.54 MHz と 292.57 MHz | 同じ (周波数は配置のたびに動く) | 合った |
| 10 番・13 番ピンに替えたとき | 配置配線が通る | 通った | 合った |
| ビットストリーム | 4,618,824 バイト | 同じ | 合った |

「LED・シリアル・AD3 で確かめる」の `sim/09-ms5351-clock-mon.v`・`-mon-tx.v`・`-mon.cst`・`-mon-tb.v` は、2026-12-15 に Verilator 5.053・Icarus Verilog 14.0 (どちらも開発版) と、上と同じ Yosys・nextpnr・gowin_pack で通した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`、`top_mon`) | 警告 0 件 | 0 件 | 合った |
| 25 MHz・50 MHz を 64 分周 | 390.625 kHz・781.25 kHz | 周期 2,560 ns・1,280 ns、H はその半分 | 合った |
| LED の周期 (25 MHz・50 MHz・27 MHz) | 1.342 秒・0.671 秒・1.243 秒 | 1024 分周に縮めて 40.960 µs・20.480 µs・37.927 µs。2<sup>15</sup> 倍すると同じ | 合った |
| 止めたままの CLK2 | 変化なし | IO75・LED とも変わり目 0 回 (LED は消えたまま) | 合った |
| シリアルの行 (2 ms の窓に縮めて 3 行) | 25 MHz・50 MHz・停止で 50 000・100 000・0 | 同じ | 合った |
| 配置配線 | MS5351 の 3 本とも上限の 133 MHz を超える | 277 MHz 以上の見積り、基準の側の `clk` は 182.55 MHz (`--freq 133` で PASS。LUT4 1295・ALU 444・DFF 717・IOB 12) | 合った |

試験台は最初に `rst` を 1 にするので、「S1 を押すまで 1 度もリセットされない」不具合はシミュレーションでは出なかった。実機で 1 行も出ずに見つかり、`top.v` に `por` を足して直した。止まっていたのは `dec_tx` の `state` で、yosys が one-hot (状態ごとに FF を 1 個あてる形) に置き換え、どの状態でもない全部 0 から始まっていた (8-26)。

確かめていない事: `top_mon` の LED の点滅の時間 (見たのは速さの順と、止まっていることだけ)、AD3 での測定、電池での動作、`-s` (設定の保存)、133 MHz を超える入力。

## 出典

自作。`uart_tx` は 7-1 の原本。

- MS5351 と `pll_clk`・`choose` の命令、CLK0〜CLK2 と 10・11・13 番ピン: Sipeed の [Tang Nano 20K の Unbox の頁](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/unbox.html)
- ボードの仕様 (MS5351・BL616・27 MHz の水晶): Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- LED の番号・ピン・510 Ω: Sipeed の [Tang Nano 20K の回路図 (3923 版)](https://dl.sipeed.com/TANG/Nano_20K/2_Schematic/v3923/Tang_Nano_20K_3923_Schematics.pdf) の 6 ページ目。並び順は同じ版の [部品配置図](https://dl.sipeed.com/TANG/Nano_20K/3_Bit_number_map/v3923/Tang_Nano_20K_3923-Assembly.pdf)
- UART のピン (69 番・70 番): Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の [`uart/src/top.cst`](https://github.com/sipeed/TangNano-20K-example/blob/main/uart/src/top.cst)
- 20K の打ち方: [Apicula](https://github.com/YosysHQ/apicula) の `examples/Makefile`
