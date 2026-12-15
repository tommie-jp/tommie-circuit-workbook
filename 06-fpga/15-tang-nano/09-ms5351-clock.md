---
book: fpga
chapter: 15
id: 15-9
title: 20K のクロック生成 IC (MS5351) で周波数を変え、FPGA の中で数える
tier: 200
source: 自作
board: BB
device: FPGA
---

# 15-9 20K のクロック生成 IC (MS5351) で周波数を変え、FPGA の中で数える

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator の lint を通し、PC のシミュレーションで数えた値を UART の字に戻して読み、
> Yosys・nextpnr・gowin_pack で Tang Nano 20K 向けの合成・配置配線・ビットストリーム作りまで通した。
> 手元の 20K で確かめたのは、BL616 の端末に入り、`pll` で今の設定を表示するところまで (2026-12-15)。
> 書き込み・周波数の変更・LED と AD3 での確かめはしていない。「見るべき値」は計算値とシミュレーションの値。

Tang Nano 20K には、27 MHz の水晶のほかに、**周波数を PC から変えられるクロック**が 3 本ある。
作っているのはクロック生成 IC の MS5351 で、設定はボードの書き込みの石 (BL616) の端末から打つ。**FPGA を書き直さずに、回路へ入るクロックを変えられる。**

この題では、MS5351 の出力の 1 本 (CLK1、FPGA の 11 番ピン) を FPGA の中の**周波数カウンタ**で数え、
ボードの USB シリアル (8-26) で PC へ送る。基準は 27 MHz の水晶。
その前に、分周したクロックでボードの LED を点滅させ、端末で打った設定が効いているかを目で確かめる。
Analog Discovery 3 (AD3) があれば、同じ回路の波をオシロで見て、周波数まで読む (「LED と AD3 で確かめる」)。

新しい原理は 2 つ。

1. **無関係な 2 つのクロックの間で、数を受け渡す方法。** 数える側は MS5351 のクロックで動き、1 秒を計る側は水晶で動く。
   またぐ信号を 1 ビットに絞り、多ビットの数は止まってから読む (9-7・9-8 の続き)
2. **±1 カウントの誤差。** 1 秒の窓の端と、数える波の端は揃っていない。数は 1 だけ動く

周波数カウンタの側は、ボードの上の配線だけで動き、読むのは PC の端末に出る数なので、AD3 は使わない。

## MS5351 を設定する

Sipeed の wiki (Tang Nano 20K の Unbox の頁) の手順。手元で実行したのは 1 と 2 だけで、3 の命令はまだ打っていない。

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

- CLK1 と `O1` の組は、wiki が「CLK1 に 50 M を出す」として `pll_clk O1=50M` を挙げているので確か。`O0` が CLK0、`O2` が CLK2 に当たることは番号からの見込みで、「LED と AD3 で確かめる」で分かる
- **MS5351 が出せる周波数の範囲と刻みは確かめていない。** wiki の例は 50 MHz と 100 MHz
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
- 書き込んだ直後の 1・2 行めは、窓が 1 秒に満たない数なので捨てる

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
    wire [31:0] value;
    wire        valid, busy;
    reg         led;

    fcount #(.GATE(GATE)) u_cnt (.clk(clk), .rst(rst), .clk_x(clk_x), .value(value), .valid(valid));
    dec_tx u_dec (.clk(clk), .rst(rst), .value(value), .start(valid), .txd(txd), .busy(busy));

    always @(posedge clk)
        if (rst)        led <= 1'b0;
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

書き込み (4 行目) は未実行。

| 見る所 | 結果 (Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63) |
| --- | --- |
| nextpnr の LUT4・ALU・DFF・IOB | 518・210・244・5 |
| 最高の周波数の見積り (`clk`、基準の側) | 289.77 MHz (27 MHz で PASS) |
| 最高の周波数の見積り (`clk_x`、測る側) | 396.67 MHz |
| `top.fs` の大きさ | 4,618,782 バイト |

- 測る側で一番長い道は、32 ビットの `xcnt + 1` の桁上げ (8-15)。見積りは 396 MHz だが、**入力のピンと MS5351 がそこまで出せるかは別の話** (未確認)。数えられる上限は実機で確かめる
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
  上の + レール (`a5` から) へ。+ レールからボードの `5V` (40 番ピン、10 列) へ赤の線を下ろす。
  電池の − は上の − レールへ、ボードの `GND` (39 番ピン、11 列) も − レールへ
- **D<sub>1</sub> は、USB のケーブルと電池を同時につないだとき、USB の 5 V が電池へ流れ込むのを止める** (01-circuits 11-11 で Pico 2 の VSYS に入れたのと同じ考え)。
  電池の 4.5 V は D<sub>1</sub> で 0.3 V ほど下がり、`5V` には約 4.2 V が入る (計算値)。USB をつなぐと USB の 5 V のほうが高いので、ボードは USB から電気を取る
- ボードは 10 列から挿し、左の 1〜9 列を電池と D<sub>1</sub> に空ける。USB-C のケーブルは書き込みのとき (図の左) だけ要る
- **`5V` のピンから入れた電気でボードが動くか、4.2 V でボードの中の電源 (3.3 V ほか) が出るかは確かめていない** (ボードの回路図を読めていない)。
  動かないときは、ニッケル水素電池 4 本 (4.8 V) に替えるか、USB-C から給電する
- ブレッドボードを流れるのはボードの電流 (100 mA 前後の見込み。測っていない) だけで、板の範囲 (1 穴 200 mA・全体 500 mA) に収まる

## LED と AD3 で確かめる

MS5351 の 3 本の出力を FPGA の中で分周し、2 通りに出す。**LED だけなら、ボードと USB のケーブルのほかに何も要らない。**

- **ボードの LED**: 2<sup>25</sup> (33 554 432) 分周。50 MHz なら 0.671 秒に 1 回点くので、目で数えられる。比べる相手に、27 MHz の水晶も同じ比で分周して 4 個めの LED に出す
- **ヘッダの IO73・IO74・IO75**: 64 分周。AD3 のオシロで読む。**読みの 64 倍が MS5351 の周波数**で、50 MHz なら 781.25 kHz になる。
  分周するのは、MS5351 の出力がヘッダに出ていないのと、50 MHz はブレッドボード (3 MHz まで) で見るには速すぎるため

### 分周の回路

`sim/09-ms5351-clock-mon.v` の最上位 `top_mon` は、次の `divmon` を 4 本ぶん (MS5351 の 3 本と 27 MHz の水晶) 並べただけの回路。LED は 0 で点くので、`slow` を反転して出す。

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
| MS5351 の CLK0 | 10 番 | 15 番 | IO73 (ヘッダの 1 番) | i10 |
| MS5351 の CLK1 | 11 番 | 16 番 | IO74 (ヘッダの 2 番) | i11 |
| MS5351 の CLK2 | 13 番 | 17 番 | IO75 (ヘッダの 3 番) | i12 |
| 27 MHz の水晶 | 4 番 | 18 番 | なし | なし |

```bash
# WSL2 の bash (06-fpga/15-tang-nano/sim で)
yosys -p "read_verilog 09-ms5351-clock-mon.v; synth_gowin -family gw2a -top top_mon -json mon.json"
nextpnr-himbaechel --json mon.json --write mon-pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=09-ms5351-clock-mon.cst --freq 200
gowin_pack -d GW2A-18C -o mon.fs mon-pnr.json
openFPGALoader -b tangnano20k mon.fs
```

書き込み (最後の行) は未実行。SRAM に書くので、USB を挿し直すと元の回路に戻る。

### 端末で打って、LED を数える

`mon.fs` を書き込んでから端末を開き、BL616 の端末に入る。4 個の LED のうち、何も打たなくても 1.24 秒に 1 回点くのが 27 MHz の水晶 (18 番)。
上から順に打ち、打つたびに LED が **10 回点くまでの時間**をストップウォッチで測る (点いた瞬間を 0 と数えて始め、10 で止める)。AD3 があれば Frequency も読む。

| 順 | 命令 | LED で見るべき値 (計算値) | AD3 で見るべき値 (計算値) | 実機 (読んで書く) |
| --- | --- | --- | --- | --- |
| 1 | (打つ前) | 18 番だけ点滅。10 回で 12.4 秒 (`[DIS]` のとき) | IO73・IO74 とも変化なし | |
| 2 | `pll_clk O0=25M` | 15 番が 10 回で 13.4 秒 | IO73 が 390.6 kHz | |
| 3 | `pll_clk O1=50M` | 16 番が 10 回で 6.7 秒 (15 番の 2 倍の速さ) | IO74 が 781.3 kHz | |
| 4 | `pll` | P・D・O の値を書き留める | 同じ | |
| 5 | `pll P0:32,0,1`、`pll D1@P0:16,0,1`、`pll O1@D1:0,0` | 16 番が 10 回で 6.7 秒のまま | IO74 が 781.3 kHz のまま | |
| 6 | `pll D1@P0:32,0,1` | 16 番が半分の速さ、10 回で 13.4 秒 | IO74 が 390.6 kHz | |
| 7 | `pll O1@D1:2,0` | 16 番がさらに 4 分の 1 の速さ、3 回で 16.1 秒 | IO74 が 97.7 kHz | |
| 8 | `pll_clk O1` | 16 番の点滅が止まる (点いたままのことも、消えたままのこともある) | IO74 が止まる | |

- **LED から周波数を出す式**: f [MHz] = 33.55 × 点いた回数 ÷ 秒。10 回で 6.7 秒なら 50 MHz。
  手で押すストップウォッチの誤差を 0.2 秒とすると、10 回 (6.7 秒) で ±3 %。回数を増やすほど細かく読める
- 5〜7 は `pll` の使い方の表示から組み立てた書き方で、通るかは確かめていない。計算は**基準 25 MHz × P ÷ D ÷ 2<sup>rdiv</sup>** で、IO73・IO74 はその 64 分の 1。
  断られたら、直前の `pll` の表示と見比べて書き方を直す
- 3 で出ているのが 54 MHz 相当なら、基準は 25 MHz でなく 27 MHz。LED では 30 回の時間で見分ける (50 MHz なら 20.1 秒、54 MHz なら 18.6 秒)。AD3 では 843.8 kHz と出る
- 7 で 16 番が 3 回で 8.1 秒 (AD3 で 195.3 kHz) なら、`rdiv` は 2 の何乗かではなく分周の比そのもの
- 2 で 16 番 (IO74) のほうが動いたら、`O0` と CLK0 の組の見込みが違う
- 5 で P0 を変えると、P0 を使う CLK0 (15 番・IO73) も動くことがある
- `-s` を付けない限り設定は保存されない。元に戻すには `pll_clk O0`・`pll_clk O1` で止める

LED だけで確かめるときは、ここで「見るべき値」へ進んでよい。ここから「計器の設定」までは、AD3 をつなぐときの図と設定。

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
- 下の − レールを GND にする。ボードの GND (20 番ピン、29 列) と、AD3 の 1−・2−・GND を入れる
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

ここからは周波数カウンタ (`top.v`) の値で、計算値とシミュレーションの値。実機で確かめていない。PC の端末 (`python3 -m serial.tools.miniterm <ポート> 115200`) に、1 秒に 1 行出る。

| 操作 | 見るべき行 | 実機 (読んで書く) |
| --- | --- | --- |
| `pll_clk O1=50M` のあと `choose uart` | `0050000000` の前後。最後の桁が ±1 動く | |
| `pll_clk O1=100M` | `0100000000` の前後 | |
| `pll_clk O1` (止める) | `0000000000` | |
| ボードの LED (15 番) | 1 秒ごとに点いたり消えたりする (報告のしるし) | |
| 50 MHz からのずれ | 水晶と MS5351 のずれの差が出る (例: 読みが 50 000 500 なら +10 ppm) | |

- MS5351 の基準は 25 MHz で、FPGA の 27 MHz の水晶とは別の物と見ている (`pll` の表示からの推定。[おまけ](09-ms5351-clock/README.md) の 3)。
  別なら 2 つの水晶の差が読みに出る。同じ水晶なら、ずれは打ち消し合って読みは設定の値とほぼ同じになる
- 設定できない周波数を打ったとき、何が出るかは確かめていない。`pll_clk` で今の設定を見てから読みと比べる

## シミュレーションでの確かめ

Verilator 5.042 (lint)・Icarus Verilog 12.0 (試験)・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack (Apicula 0.35.dev3) で、
`sim/09-ms5351-clock-top.v`・`-fcount.v`・`-dec.v`・`.cst`・`-tb.v` と 7-1 の `sim/01-uart-tx.v` を通した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`、`top`) | 警告 0 件 | 0 件 | 合った |
| 50・100・200 MHz (3 行めから) | 100 000・200 000・400 000 | 同じ | 合った |
| 300.03 MHz・1 MHz | 600 060・2 000 | 同じ | 合った |
| 12.345 679 MHz (40 行) | 24 691 が 25 回、24 692 が 13 回 | 同じ (ほかに 1 行めの 0 と 2 行めの 24 697) | 合った |
| 止めたとき | 0 | 0 が続く | 合った |
| 行の形 | 10 桁と改行 | 10 桁・CR・LF | 合った |
| 配置配線 | LUT4 518・ALU 210・DFF 244・IOB 5、289.77 MHz と 396.67 MHz | 同じ (周波数は配置のたびに動く) | 合った |
| 10 番・13 番ピンに替えたとき | 配置配線が通る | 通った | 合った |
| ビットストリーム | 4,618,782 バイト | 同じ | 合った |

「LED と AD3 で確かめる」の `sim/09-ms5351-clock-mon.v`・`-mon.cst`・`-mon-tb.v` は、2026-12-15 に Verilator 5.053・Icarus Verilog 14.0 (どちらも開発版) と、上と同じ Yosys・nextpnr・gowin_pack で通した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`、`top_mon`) | 警告 0 件 | 0 件 | 合った |
| 25 MHz・50 MHz を 64 分周 | 390.625 kHz・781.25 kHz | 周期 2,560 ns・1,280 ns、H はその半分 | 合った |
| LED の周期 (25 MHz・50 MHz・27 MHz) | 1.342 秒・0.671 秒・1.243 秒 | 1024 分周に縮めて 40.960 µs・20.480 µs・37.927 µs。2<sup>15</sup> 倍すると同じ | 合った |
| 止めたままの CLK2 | 変化なし | IO75・LED とも変わり目 0 回 (LED は消えたまま) | 合った |
| 配置配線 | 4 本とも 200 MHz を超える | 453 MHz 以上の見積り (LUT4 112・ALU 104・DFF 100・IOB 11) | 合った |

確かめていない事: 書き込み、周波数を変える命令、`O0` と CLK0 の組、MS5351 の周波数の範囲と刻み・基準の水晶、
入力のピンが受けられる上限、実機の読み。

## 出典

自作。`uart_tx` は 7-1 の原本。

- MS5351 と `pll_clk`・`choose` の命令、CLK0〜CLK2 と 10・11・13 番ピン: Sipeed の [Tang Nano 20K の Unbox の頁](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/unbox.html)
- ボードの仕様 (MS5351・BL616・27 MHz の水晶): Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- UART のピン (69 番・70 番): Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の [`uart/src/top.cst`](https://github.com/sipeed/TangNano-20K-example/blob/main/uart/src/top.cst)
- 20K の打ち方: [Apicula](https://github.com/YosysHQ/apicula) の `examples/Makefile`
