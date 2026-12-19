---
book: fpga
chapter: 11
id: 11-17
title: PicoRV32 を実物の FPGA に載せる — 同じ機械語を Soft-FPGA と比べる
tier: 300
source: 自作 (CPU は YosysHQ の PicoRV32、ISC ライセンス。picorv32.v はこのリポジトリに置かない。枠と uart_tx は 11-13・7-1、最上位のリセットの作りは 11-12)
board: BB
device: FPGA
hwtest: 2026-12-19
---

# 11-17 PicoRV32 を実物の FPGA に載せる — 同じ機械語を Soft-FPGA と比べる

> [!WARNING]
> **ブレッドボードに組んで、USB シリアル変換と AD3 でつないではいない。** Tang Nano 20K に書き込み、CPU の UART の字と `pin0` の反転の間隔を
> FPGA の中で見る自動の試験は通した (2026-12-19、「実機の自動テスト」)。端末での表示と AD3 での測定はしていない。
> 「見るべき値」の時間はシミュレーションの値と計算値で、AD3 で測った値ではない。
> CPU の最高クロックは、UART とピンの無い別の回路で測った ([おまけ](17-picorv32-fpga/README.md))。

11-16 では、PicoRV32 を Pico 2 の Soft-FPGA で回し、出力ピンの周期から「1 秒に何命令」を測る仕掛けを作った。
この題では、**同じ Verilog と同じ機械語** (`blink.hex`) を実物の FPGA (Tang Nano 20K) に載せる。
FPGA では、1 クロックは水晶の 27 MHz で決まる。出力ピンの反転は 11-16 と同じ 15 019 クロックごとなので、周期は計算で出る。
それを AD3 で測り、Soft-FPGA の値と並べる。PC の端末には `Hello, RISC-V!` が出る。
Tang Nano 9K で組むときは、合成と配置配線の結果の後の「Tang Nano 9K で組むとき」を開く (8-2)。

回路は 11-12 と同じブレッドボード (Tang Nano 20K・USB シリアル変換・AD3) を使う。図は [11-12 の図2・図3](12-6502-fpga.md) を見る
(前の題と同じ基板に載せる回路だけを替える題なので、回路図と実体配線図を再掲しない)。ピンの役だけが替わる。

| ヘッダのピン (11-12 の役) | この題の役 | AD3 |
| --- | --- | --- |
| IO77 (並び 05、`TXD`) | `uart_tx`。USB シリアルの RXD へ | DIO0 |
| IO73 (並び 01、`KBD`) | `pin0`。出力ピンの 0 番 | DIO2 |
| IO74 (並び 02、`DSP`) | `dbg_trap`。CPU が止まったら 1 | DIO3 |
| IO27 (並び 08、`RXD`) | 使わない。**USB シリアルの TXD からの線を外す** | (DIO1 は使わない) |

20K のヘッダのピンは全部 3.3 V (8-25)。USB シリアル変換は信号が 3.3 V の物を使う (11-12)。
IO75 (並び 03) はボードの上で BL616 の起動の切り替え (BOOT) につながるので使わない (8-2)。IO85 (並び 04) はボードの TF カードの差し込み口にもつながるので、11-12 から使わない (8-2)。
並び 06・07 と 15〜18 のピン (IO15〜IO20) はボードの LED にもつながる (8-25) ので、外へ出す信号には使わない。
IO27 の線を外すのは、この題の回路が IO27 を使わず、使わないピンの扱いが道具で決まるため。外しておけば、USB シリアルの出力とぶつかる心配が無い。
15-8 では同じ設計を 20K のボードの USB シリアル (69 番) と LED (15 番・16 番) に割り当てた。この題では AD3 で `pin0` の周期を測るので、ヘッダに出す。
電池で動かすときの配線も 11-12 の図3 のまま (電池の + から D<sub>1</sub> を通してボードの `5V` (並び 40) へ。8-3 と同じで、`5V` から入れて動くかは確かめていない)。

## 決めたこと

| 項目 | 決め | 理由 |
| --- | --- | --- |
| 回路 | 11-13 の `rv_frame.v`・`rv_cpu.v` (PicoRV32) をそのまま。足すのは最上位の `top.v` だけ | Soft-FPGA (11-16) と同じ `.v` を載せる |
| クロック | ボードの 27 MHz をそのまま | 20K の配置配線の見積りで最高 118.2〜122.6 MHz (9K は 57.1〜62.8 MHz)。余裕がある。PLL も分周も要らない |
| RAM | 4 KB (1024 語)。中身は `$readmemh("blink.hex")` | 合成の道具は `$readmemh` を読んで、ブロック RAM の初めの値にする (8-24)。11-16 の `initial` の並びは要らない |
| UART | 115 200 bps、8N1 (27 MHz ÷ 234 = 115 385 bps) | 11-13 の試験台と同じ |
| リセット | 電源を入れた直後の 15 クロックと、S1 を押している間 | 11-12 の `top.v` と同じ作り。20K の S1 は押すと 1 なので、包み (`top20k`) で反転する |
| ブレッドボードに出す信号 | TXD (115 200 bps) と `pin0` (899 Hz) | どちらも 3 MHz 以下 (8-13)。27 MHz のクロックは外に出さない |

## Verilog

`top.v`:

```verilog
// top.v  11-13 の枠 (rv_frame) と PicoRV32 を載せる最上位 (11-17)。27 MHz でそのまま回す
// リセットは電源を入れた直後の 15 クロックと、rst_n が 0 の間。Tang Nano 20K では top20k が S1 (押すと 1) を反転して入れる
module top (
    input  wire clk,        // ボードの 27 MHz (20K は 4 番ピン、9K は 52 番ピン)
    input  wire rst_n,      // 0 でリセット。20K は top20k で反転した S1、9K は S1 (4 番ピン、押すと 0)
    output wire uart_tx,    // USB シリアルの RXD へ (115 200 bps)
    output wire pin0,       // 出力ピンの 0 番。blink が 3004 命令ごとに反転する
    output wire dbg_trap    // CPU が実行できない命令で止まったら 1
);
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk)
        if (por != 4'hf) por <= por + 4'd1;

    reg [1:0] rst_sync;                    // ボタンは 2 段で受ける (9-2)
    reg       rst;                         // リセットはフリップフロップから出す (11-12)
    initial rst = 1'b1;
    always @(posedge clk) begin
        rst_sync <= {rst_sync[0], rst_n};
        rst      <= (por != 4'hf) || !rst_sync[1];
    end

    wire [7:0] pin;
    /* verilator lint_off PINCONNECTEMPTY */
    rv_frame #(.MEM_WORDS(1024), .HEX("blink.hex"), .CLK_HZ(27_000_000), .BAUD(115_200)) u (
        .clk(clk), .rst(rst), .txd(uart_tx), .pin(pin), .halt(), .exit_code(),
        .trap(dbg_trap), .bad_addr());
    /* verilator lint_on PINCONNECTEMPTY */
    assign pin0 = pin[0];

    /* verilator lint_off UNUSEDSIGNAL */
    wire [6:0] unused = pin[7:1];
    /* verilator lint_on UNUSEDSIGNAL */
endmodule
```

- 11-12 の `top.v` と同じく、リセットはフリップフロップから出す。ボタンは 2 段で受ける (9-2)
- 枠の `halt`・`exit_code`・`bad_addr` は使わないので閉じる。`blink` は止まらないプログラムである
- `rv_frame.v` は 1 字も替えていない。RAM は「番地を入れた次のクロックに読める」形で書いてあるので、ブロック RAM になる (下の合成の結果)

`top.v` はボタンを「押すと 0」として受ける。20K の S1 は押すと 1 なので、反転する包み (`top20k.v`、`sim/17-rv-top-20k.v`) を最上位にする (11-12 の `top20k` と同じ形)。

```verilog
// 11-17 の top を Tang Nano 20K に載せる包み。20K の S1 は押すと 1 なので反転して rst_n へ
module top20k (
    input  clk,        // 4 番ピン。27 MHz
    input  btn,        // 88 番ピン。S1 (押すと 1)
    output uart_tx,    // ヘッダの並び 05。FPGA の 77 番
    output pin0,       // ヘッダの並び 01。FPGA の 73 番
    output dbg_trap    // ヘッダの並び 02。FPGA の 74 番
);
    top u (.clk(clk), .rst_n(~btn), .uart_tx(uart_tx), .pin0(pin0), .dbg_trap(dbg_trap));
endmodule
```

ピンの割り当て (`rv-20k.cst`、`sim/17-rv-top-20k.cst`):

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "btn" 88;
IO_PORT "btn" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "uart_tx" 77;
IO_PORT "uart_tx" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "pin0" 73;
IO_PORT "pin0" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dbg_trap" 74;
IO_PORT "dbg_trap" IO_TYPE=LVCMOS33 DRIVE=8;
```

4 番 (27 MHz) と 88 番 (S1) は 11-12 の 20K と同じ。ボタンは `PULL_MODE=DOWN` にする (押していない間を 0 にするため。8-25)。

## 動かす (PC での確かめと合成)

```bash
# WSL2 の bash
cd 06-fpga/11-cpu/sim
PICORV32=<取ってきた所>/picorv32/picorv32.v sh 17-rv-top-run.sh
```

`17-rv-top-run.sh` は、本文のファイル名で作業用のフォルダに並べてから、lint・試験台を回し、20K と 9K の合成・配置配線・ビットストリーム作りを回す。20K の分で打つのは次の 3 行である。

```bash
# WSL2 の bash (17-rv-top-run.sh が 20K の分で打つ 3 行)
yosys -p "read_verilog -defer top20k.v top.v rv_frame.v rv_cpu.v uart_tx.v picorv32.v; synth_gowin -family gw2a -top top20k -json rv20k.json; stat"
nextpnr-himbaechel --json rv20k.json --write rv20k_pnr.json --device GW2AR-LV18QN88C8/I7 \
  --vopt family=GW2A-18C --vopt cst=rv-20k.cst --freq 27
gowin_pack -d GW2A-18C -o rv20k.fs rv20k_pnr.json
```

- `-family gw2a` は 20K の系列 (GW2A) の部品の表で合成する指定。機種の名前の替え方は 8-25
- `-defer` を付けないと、yosys は `rv_frame` を既定のパラメータ (`HEX = "hello.hex"`) でも 1 度組み立てようとして、「`hello.hex` が開けない」と止まる。
  `-defer` で、`top` が渡したパラメータ (`blink.hex`) で組み立てるまで待たせる
- `blink.hex` は yosys を走らせる所に置く

```text
lint top (-Wall、PicoRV32 の中は lint.vlt で外す): 0 warnings
UART: "Hello, RISC-V!\n" (15 字)
rst_n を離してから最初のスタートビットまで 56 クロック、最後の字のスタートビットまで 32844 クロック
pin0 の 2 回めの反転: 前の反転から 15019 クロック
pin0 の 3 回めの反転: 前の反転から 15019 クロック
pin0 の 4 回めの反転: 前の反転から 15019 クロック
pin0 の 5 回めの反転: 前の反転から 15019 クロック
rst_n を離してから pin0 の最初の反転まで 47878 クロック
pin0 の周期 30038 クロック = 1112.519 us、898.86 Hz。trap = 0
PASS
Verilator と iverilog で同じ
== Yosys 0.70+16 synth_gowin -family gw2a top20k
ALU 368  DFF 93  DFFE 221  DFFR 69  DFFRE 231  DFFS 1  DFFSE 12  IBUF 2  LUT1 98  LUT2 174  LUT3 475  LUT4 710  MUX2_LUT5 243  MUX2_LUT6 22  MUX2_LUT7 6  MUX2_LUT8 1  OBUF 3  RAM16SDP4 32  SPX9 2
20K nextpnr --seed なし: 119.89 MHz (PASS at 27.00 MHz)
20K nextpnr --seed 1: 122.55 MHz (PASS at 27.00 MHz)
20K nextpnr --seed 2: 121.94 MHz (PASS at 27.00 MHz)
20K nextpnr --seed 3: 118.19 MHz (PASS at 27.00 MHz)
== 20K の Device utilisation (--seed なし)
                   IOB:       5/     66     7%
                  LUT4:    2111/  20736    10%
             MUX2_LUT5:     243/  10368     2%
             MUX2_LUT6:      22/   5184     0%
             MUX2_LUT7:       6/   2592     0%
             MUX2_LUT8:       1/   2592     0%
                   ALU:     398/  15552     2%
                   DFF:     819/  15552     5%
             RAM16SDP4:      32/    648     4%
                 BSRAM:       2/     46     4%
rv20k.fs: 7261512 バイト
```

この後に 9K の合成・配置配線・ビットストリーム作りの出力が続き、最後に `PASS (全部)` と出る。9K の分の出力は下の「Tang Nano 9K で組むとき」に置いた。

試験台 (`sim/17-rv-top-tb.v`) は `top` を 27 MHz で回し、`uart_tx` のピンから字を読み戻して、`pin0` の反転をクロックで数える (読み方は 11-13 の試験台と同じ)。

### 合成と配置配線の結果

OSS CAD Suite の Yosys 0.70+16 と nextpnr-himbaechel 0.11.1-179 で、20K (GW2AR-18) に向けて数えた (`--seed` 指定なし)。

| 種類 | 数 | GW2AR-18 の中の割合 |
| --- | --- | --- |
| LUT (nextpnr の LUT4) | 2 111 | 20 736 の 10 % |
| フリップフロップ (DFF) | 819 | 15 552 の 5 % |
| 桁上げの回路 (ALU) | 398 | 2 % |
| ブロック RAM (BSRAM) | 2 (4 KB の RAM) | 46 の 4 % |
| 分散 RAM (RAM16SDP4) | 32 (PicoRV32 のレジスタ x0〜x31) | 648 の 4 % |
| 入出力 (IOB) | 5 | 7 % |

| `--seed` | 最高周波数 (配置配線の後) | 27 MHz で |
| --- | --- | --- |
| 指定なし | 119.89 MHz | PASS |
| 1 | 122.55 MHz | PASS |
| 2 | 121.94 MHz | PASS |
| 3 | 118.19 MHz | PASS |

- yosys の数え方では LUT 1 457・フリップフロップ 627・ALU 368 (上の出力)。nextpnr は配置のときに足す分を含めて数えるので多くなる
- 4 KB の RAM はブロック RAM 2 個 (`SPX9`) に入った。バイトごとに書ける RAM として読み取られている
- 一番遅い道は、RAM から読んだデータが PicoRV32 の中の `reg_out` に入るまでで、8.34 ns
- 11-12 の 6502 (20K で LUT 1 410、最高 46.28 MHz) と比べると、LUT は 1.5 倍で、最高周波数は 2.6 倍。PicoRV32 は 1 命令を何クロックにも分ける作りなので、1 クロックの中の仕事が少ない
- `rv20k.fs` (7 261 512 バイト) までできた。書き込むには `openFPGALoader -b tangnano20k rv20k.fs` (8-25)。**書き込みは未実行**

### Tang Nano 9K で組むとき

<details><summary>9K のピンの対応・制約ファイル・合成と配置配線の結果</summary>

9K では、ブレッドボードは 11-12 の図6・図7 (9K の図) をそのまま使い、ピンは 11-12 の 9K の割り当てに合わせる。

| 信号 | 20K のヘッダ (FPGA のピン) | 9K のヘッダ (FPGA のピン) | AD3 |
| --- | --- | --- | --- |
| `uart_tx` (11-12 の TXD) | IO77 (並び 05) | IO27 (並び 07) | DIO0 |
| `pin0` (11-12 の KBD) | IO73 (並び 01) | IO25 (並び 05) | DIO2 |
| `dbg_trap` (11-12 の DSP) | IO74 (並び 02) | IO26 (並び 06) | DIO3 |
| 使わない (11-12 の RXD)。USB シリアルの TXD からの線を外す | IO27 (並び 08) | IO28 (並び 08) | (DIO1 は使わない) |
| クロック (27 MHz) | ボードの上 (4 番) | ボードの上 (52 番) | — |
| リセットのボタン S1 | ボードの上 (88 番、押すと 1) | ボードの上 (4 番、**押すと 0**) | — |

- **9K の右の列の `IO79`〜`IO86` (BANK3) は 1.8 V** なので使わない (0-3)。IO25〜IO28 は 3.3 V の列
- 電池で動かすときの配線は 11-12 の図7 のまま (電池の + から D<sub>1</sub> を通してボードの `5V` へ。`5V` から入れて動くかは確かめていない、8-3)
- 端末でつなぐときは、IO28 の線を外してから 9K に `rv.fs` を書き込む (`openFPGALoader -b tangnano9k rv.fs`、8-4。**未実行**)。計器の設定の IO77・IO73・IO74 は IO27・IO25・IO26 と読み替える
- 9K のボタンは押すと 0 なので、`top` をそのまま最上位にする (`top20k` は要らない)。制約ファイル `rv.cst` (`sim/17-rv-top.cst`) は次のとおり

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "uart_tx" 27;
IO_PORT "uart_tx" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "pin0" 25;
IO_PORT "pin0" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dbg_trap" 26;
IO_PORT "dbg_trap" IO_TYPE=LVCMOS33 DRIVE=8;
```

`17-rv-top-run.sh` が 9K の分で打つ 3 行は次のとおり。

```bash
# WSL2 の bash (17-rv-top-run.sh が 9K の分で打つ 3 行)
yosys -p "read_verilog -defer top.v rv_frame.v rv_cpu.v uart_tx.v picorv32.v; synth_gowin -top top -json rv.json; stat"
nextpnr-himbaechel --json rv.json --write rv_pnr.json --device GW1NR-LV9QN88PC6/I5 \
  --vopt family=GW1N-9C --vopt cst=rv.cst --freq 27
gowin_pack -d GW1N-9C -o rv.fs rv_pnr.json
```

```text
== Yosys 0.70+16 synth_gowin top
ALU 368  DFF 93  DFFE 221  DFFR 69  DFFRE 232  DFFS 1  DFFSE 12  IBUF 2  LUT1 113  LUT2 140  LUT3 419  LUT4 751  MUX2_LUT5 205  MUX2_LUT6 19  MUX2_LUT7 5  MUX2_LUT8 1  OBUF 3  RAM16SDP4 32  SPX9 2
nextpnr --seed なし: 62.23 MHz (PASS at 27.00 MHz)
nextpnr --seed 1: 57.08 MHz (PASS at 27.00 MHz)
nextpnr --seed 2: 62.83 MHz (PASS at 27.00 MHz)
nextpnr --seed 3: 62.70 MHz (PASS at 27.00 MHz)
== nextpnr-0.11.1-179-g2747fb63 の Device utilisation (--seed なし)
                   IOB:       5/     71     7%
                  LUT4:    2077/   8640    24%
             MUX2_LUT5:     205/   4320     4%
             MUX2_LUT6:      19/   2160     0%
             MUX2_LUT7:       5/   1080     0%
             MUX2_LUT8:       1/   1080     0%
                   ALU:     398/   6480     6%
                   DFF:     820/   6480    12%
             RAM16SDP4:      32/    270    11%
                 BSRAM:       2/     26     7%
rv.fs: 3556722 バイト
PASS (全部)
```

| 種類 | 数 | GW1NR-9 の中の割合 |
| --- | --- | --- |
| LUT (nextpnr の LUT4) | 2 077 | 8 640 の 24 % |
| フリップフロップ (DFF) | 820 | 6 480 の 12 % |
| 桁上げの回路 (ALU) | 398 | 6 % |
| ブロック RAM (BSRAM) | 2 (4 KB の RAM) | 26 の 7 % |
| 分散 RAM (RAM16SDP4) | 32 (PicoRV32 のレジスタ x0〜x31) | 270 の 11 % |
| 入出力 (IOB) | 5 | 7 % |

- 最高周波数は 57.08〜62.83 MHz (`--seed` 指定なし・1・2・3 の 4 回)。どれも 27 MHz で PASS
- yosys の数え方では LUT 1 423・フリップフロップ 628・ALU 368。一番遅い道は PicoRV32 の中 (演算の入力 `pcpi_rs1` から大小の比較を通って結果の `alu_out_q` まで) で、16.07 ns
- 11-12 の 6502 の 9K (11-20 で数えて LUT 1 443、最高 22.6〜25.3 MHz で 27 MHz に届かない) と比べると、LUT は 1.4 倍で、最高周波数は 2.5 倍ほど

</details>

## 端末でつなぐ

1. IO27 (ヘッダの並び 08) の線を外してから、Tang Nano 20K に `rv20k.fs` を書き込む
2. PC で USB シリアルのポートを開く。115 200 bps、8 ビット、パリティなし、ストップ 1 (`picocom -b 115200 /dev/ttyUSB0` など)
3. S1 を押して離す。端末に `Hello, RISC-V!` が 1 行出る。押すたびに 1 行出る
4. その後は `pin0` (IO73) が 899 Hz の方形波を出し続ける

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0 を `TXD` (IO77)、DIO2 を `pin0` (IO73)、DIO3 を `dbg_trap` (IO74) につなぐ。DIO は 3.3 V。GND を共通にする (0-4) |
| `pin0` を測る | 標本化 1 MHz、500 µs/div (µ はマイクロ。窓 5 ms)。DIO2 の立ち上がりでトリガ。続く 2 つの立ち上がりにカーソルを置く |
| `TXD` を読む | 標本化 10 MHz、20 µs/div。DIO0 の立ち下がりでトリガ (Single)。S1 を押して離す。読み下しは UART (115 200 bps、8N1) |

## Logic に見えるはずの画面

時刻はシミュレーションのクロックの数 × 37.037 ns (27 MHz) で、測った値ではない。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/logic/17-picorv32-fpga-1.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図1 pin0 は 30 038 クロックで 1 周期。27 MHz なら 1.1125 ms (899 Hz)
device: ad3
time: 500us/div
start: -500us
sample: 1MHz
signals:
  PIN0: dio2 edges -500us=0 0us=1 556.259us=0 1112.519us=1 1668.778us=0 2225.037us=1 2781.296us=0 3337.556us=1 3893.815us=0 4450.074us=1
cursors: [0us, 1112.519us]
trigger: PIN0 rising at 0s
```

</details>

- ΔX (Δ はデルタ) = 1.1125 ms が 6008 命令ぶん。**1 秒の命令の数 = 6008 ÷ ΔX = 540 万命令/s**
- 反転から反転までは 15 019 クロック = 556.26 µs。11-16 の Soft-FPGA と**クロックの数は同じ**で、1 クロックの長さだけが違う

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/logic/17-picorv32-fpga-2.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 S1 を離した後の TXD。H と e の間隔は 86.74 µs
device: ad3
time: 20us/div
start: -10us
sample: 10MHz
signals:
  TXD: dio0 edges -10us=1 0us=0 34.667us=1 43.333us=0 60.667us=1 69.333us=0 78us=1 86.741us=0 95.407us=1 104.074us=0 112.741us=1 121.407us=0 138.741us=1 156.074us=0 164.741us=1 173.481us=0
decode:
  UART: uart TXD baud 115385 8N1 ascii
cursors: [0us, 86.741us]
trigger: TXD falling at 0s
```

</details>

- `H` (0x48) と `e` (0x65) のスタートビットの間隔は 2342 クロック = 86.74 µs (11-13 の図3 と同じ)
- S1 を離してから最初のスタートビットまでは 55 クロック (2.0 µs) ほど。ボタンを 2 段で受ける分と、スタックの用意の命令の分である

## 見るべき値

シミュレーションの値と計算値 (AD3 で測った値ではない)。反転から反転までのクロックの数は、20K の実機でも同じだった (「実機の自動テスト」)。Soft-FPGA の列は 11-16 で、時間は測って書く。

| 項目 | 実物の FPGA (この題) | Soft-FPGA (11-16) | 分かること |
| --- | --- | --- | --- |
| Verilog と機械語 | `rv_frame.v`・`rv_cpu.v`・`picorv32.v`・`blink.hex` | 同じ | 替えたのは最上位 (`top.v` と `rv116.cpp`) と RAM の中身の入れ方だけ |
| 反転から反転まで | 15 019 クロック・3004 命令 | 15 019 クロック・3004 命令 | 回路の動きはクロックの単位で同じ |
| 1 クロック | 37.037 ns (27 MHz。水晶で決まる) | (測って書く) µs。見積りは 8〜15 µs | FPGA は回路がそのまま動く。Soft-FPGA は計算する |
| `pin0` の周期 | 1.1125 ms (899 Hz、図1 の ΔX) | (測って書く)。見積りは 0.23〜0.46 s | 同じ測り方で比べられる |
| 1 秒の命令の数 | 540 万命令/s (6008 ÷ 1.1125 ms) | (測って書く)。見積りは 1.3 万〜2.6 万命令/s | 見積りが合っていれば 200〜400 倍 |
| 1 字の間隔 | 86.74 µs (2342 クロック) | 162 クロック (1 ビット 16 クロックにしたため) | UART の速さは、クロックの数で決めている |
| 最高周波数 (配置配線の見積り) | 118.2〜122.6 MHz (4 回) | — | 27 MHz の 4.4 倍。PLL (8-10) で上げる余地がある |
| 最高クロック (20K の実機) | 151〜173 MHz まで失敗 0 (2026-12-17 に測った) | — | 配置とプログラムで変わる。測り方は下 |
| LUT・フリップフロップ・ブロック RAM | 2 111・819・2 | — (`.uf2` は 123 392 バイト) | GW2AR-18 の 10 % |

PC の Verilator では、同じ回路が 1 秒に 1200〜1300 万クロック回った (11-16 の参考の値)。27 MHz の実物の FPGA は、その 2 倍ほどの速さで動くことになる。

### 実機で測った最高クロック

PicoRV32 のクロックを PLL で上げ、間違え始める所を Tang Nano 20K で探した。**見積りが 118〜126 MHz の配置が、151〜173 MHz まで間違えずに動いた。**
計算の答えを JTAG で読んで比べたので、クロックを変えても UART のボーレートを気にしなくてよい。

| プログラム | 失敗 0 の最高 (配置 4 通り) | 失敗の最低 |
| --- | --- | --- |
| 256 個の数を RAM に書いて足す | 162〜173 MHz | 165〜174 MHz |
| 引き算・シフト・関数呼び出しなどを混ぜる | 152〜165 MHz | 153〜166 MHz |

同じ配置でも、プログラムを替えると限界が下がることがある。ボード 1 枚・室温の値なので、**ふだん使うクロックは見積りの内側にする**。
これは FPGA の内部の速さで、ピンに出る信号の速さではない。
測り方と、TD4・6502・PDP-11 などほかの CPU の結果、配線の遅れつきのシミュレーション ([9-16](../09-timing/16-ev-sim.md)) で限界を当てた結果 (実機との差は平均 7 %) は[おまけ](17-picorv32-fpga/README.md)にまとめた。

## 実機の自動テスト

ブレッドボード・USB シリアル変換・AD3 を使わずに、本文の `top` を Tang Nano 20K に書き込んで試した
(`PICORV32=<picorv32.v の置き場> npm run fpga:hw -- 11-17`。仕組みは `tests/fpga-hw/README.md`)。
`top.v`・`rv_frame.v`・`rv_cpu.v`・`picorv32.v`・`blink.hex` をそのまま使い、27 MHz で回した。リセットは `top` の中の書き込んだ直後の 15 クロックだけで、S1 はつながない。

`uart_tx` と `pin0` はピンに出さず、FPGA の中に置いた見張りの回路で見る。
`uart_tx` は 11-12 の `uart_rx` で受けて最初の 16 字を控え、`pin0` は反転から反転までのクロックを数える。
見張りの回路は、控えた字と数を 1 秒に 1 行、ボードの USB シリアルで PC に送る。

| 見る物 | 期待 (試験台の値) | 実機 | 結果 |
| --- | --- | --- | --- |
| UART の字 | `Hello, RISC-V!` と改行 (15 字) | 同じ 15 字。ストップビットの誤りは 0 | 合った |
| `pin0` の反転の間隔 (2 回めから) | 15 019 クロック | 最小も最大も 15 019 | 合った |
| 10 秒の反転の数 | 27 000 000 × 10 ÷ 15 019 = 17 977.2 | 17 977 | 合った |
| `dbg_trap` | 0 (CPU は止まらない) | 0 | 合った |

反転の間隔は 10 秒の間 (約 1 万 8 千回) 1 クロックも揺れなかった。27 MHz の FPGA でも、CPU はシミュレーションとクロックの単位で同じに動いている。
`pin0` の周期は、この間隔の 2 倍の 30 038 クロック = 1.1125 ms (27 MHz の水晶が正確なら) になる。水晶の誤差を含めた周期は、AD3 で測らないと分からない。

2026-12-19 に手元の 20K で 3 回合格した。`--broken` (枠が UART の「送っている間は待て」を守らない) は、届く字が `H` の 1 字だけになって不合格になった。
`uart_tx` は送っている間の字を受け取らないので、CPU が待たずに書いた残りの 14 字は消える。
この包みの配置配線の見積りは 160.44 MHz (`--seed` 指定なしの 1 回)。

## シミュレーションでの確かめ (対象外を含む)

Verilator 5.042・iverilog 12・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179 (OSS CAD Suite) で `sim/17-rv-top-run.sh` を走らせた。
PicoRV32 は YosysHQ/picorv32 の `ef203c2`。置き場は `sim/17-rv-top.v` (`top.v`)・`sim/17-rv-top-20k.v` (`top20k.v`)・`sim/17-rv-top-20k.cst` (`rv-20k.cst`)・`sim/17-rv-top.cst` (`rv.cst`)・`sim/17-rv-top-tb.v`・`sim/16-blink.hex` (`blink.hex`)・
`sim/16-rv-pico.vlt` (`lint.vlt`) と、11-13 の `sim/13-rv-frame.v`・`sim/13-rv-cpu-picorv32.v`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`、`top` を最上位、PicoRV32 の中は `lint.vlt` で外す) | 警告 0 件 | 0 件 | 合った |
| UART の字 (`uart_tx` のピンから) | `Hello, RISC-V!` と改行 | 同じ (Verilator・iverilog) | 合った |
| `pin0` の反転の間隔 | 15 019 クロック | 2〜5 回めの反転とも 15 019 | 合った |
| `pin0` の周期 | 30 038 クロック = 1.1125 ms、899 Hz | 1112.519 µs、898.86 Hz | 合った |
| 1 秒の命令の数 | 540 万 | 27 000 000 × 3004 ÷ 15 019 = 5 400 359 | 合った (計算) |
| 最初のスタートビット | S1 を離して 55 クロックほど | 試験台は 56 クロックめで気づく (立ち下がりは 55) | 合った |
| 合成 (20K、`-family gw2a`、`top20k` を最上位) | LUT 1 457・フリップフロップ 627・ALU 368・SPX9 2 | LUT1 98 + LUT2 174 + LUT3 475 + LUT4 710、DFF の 6 種の和 627 | 合った |
| 配置配線 (20K) | LUT4 2 111・DFF 819・BSRAM 2、最高 118.19〜122.55 MHz | 「動かす」の出力のとおり | 合った |
| ビットストリーム (20K) | `rv20k.fs` ができる | 7 261 512 バイト | 合った |
| 合成 (9K) | LUT 1 423・フリップフロップ 628・ALU 368・SPX9 2 | LUT1 113 + LUT2 140 + LUT3 419 + LUT4 751、DFF の 6 種の和 628 | 合った |
| 配置配線 (9K) | LUT4 2 077・DFF 820・BSRAM 2、最高 57.08〜62.83 MHz | 「Tang Nano 9K で組むとき」の出力のとおり | 合った |
| ビットストリーム (9K) | `rv.fs` ができる | 3 556 722 バイト | 合った |

確かめていない数: 9K への書き込み・端末の表示・図1 と図2 の AD3 での測定 (20K への書き込みと、UART の字と反転の間隔は「実機の自動テスト」で確かめた)。使わないピン (20K の IO27、9K の IO28) の扱いは確かめていない (線を外す手順にした)。

## 出典

- 自作。CPU は [PicoRV32](https://github.com/YosysHQ/picorv32) (YosysHQ、ISC ライセンス)。枠は 11-13、プログラムは 11-16、最上位のリセットとブレッドボードは 11-12
- Tang Nano 20K のクロック (4 番)・ボタン (88 番、押すと 1): Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の制約ファイル (8-25)
- Tang Nano 9K のクロック (52 番)・ボタン (4 番): Sipeed の [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) の `led/src/9K_LED_project.cst`
- GW2AR-18・GW1NR-9 の LUT・フリップフロップ・ブロック RAM の数: nextpnr-himbaechel の `Device utilisation` と Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)・[Tang Nano 9K のページ](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- 合成と配置配線の道具: [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build) (Yosys・nextpnr-himbaechel・gowin_pack)
