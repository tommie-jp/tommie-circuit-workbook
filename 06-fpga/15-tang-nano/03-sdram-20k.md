---
book: fpga
chapter: 15
id: 15-3
title: 20K の SDRAM を読み書きする — 初期化・リフレッシュ・CAS レイテンシ
tier: 200
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-17
---

# 15-3 20K の SDRAM を読み書きする — 初期化・リフレッシュ・CAS レイテンシ

> [!WARNING]
> **Tang Nano 20K の実機で、全部の語を書いて読み戻せることと、リフレッシュが効いていることを確かめた** (2026-12-16・17、下の「実機での結果」)。
> 結果の LED の光・電池での動作・温度や電源を変えたときの余裕も見ていない。
> 図2 と、リフレッシュの間隔などの時刻は、自作の SDRAM のモデルを使ったシミュレーションの値である。

Tang Nano 20K の FPGA (GW2AR-18) は、パッケージの中に **64 Mbit の SDRAM** を抱えている。ブロック RAM (828 kbit) の約 80 倍あり、
画面 1 枚の絵や CPU の主記憶が載る。ただし SRAM のように番地を出せば値が出る物ではなく、**命令を順に送って使う**。

この題では、命令を出す小さなコントローラを自作し、32 ビット × 2 097 152 語を全部書いて読み戻す。
覚えることは 3 つで、電源を入れた直後の**初期化**、放っておくと消えるのを防ぐ**リフレッシュ**、読み出しが遅れて出てくる **CAS レイテンシ**。

Analog Discovery 3 は入れない (SDRAM の線はパッケージの中でつながっていて、ピンが外に出ていない)。実体配線図は、ボードを電池で動かす配線 (図3) だけを描く。
画面の図は、シミュレーションの時刻で描いた命令の並び (図2) にする。

## SDRAM の中身

| 項目 | 値 | 出所 |
| --- | --- | --- |
| 容量 | 64 Mbit。512 K 語 × 4 バンク × 32 ビット | Gowin の DS226 |
| 1 バンクの中 | 2048 行 × 256 列 × 32 ビット | 同上 |
| 番地の線 | 11 本 (行は 11 本、列は下の 8 本) とバンクの 2 本 | 同上 |
| リフレッシュ | 64 ms の間に 4096 回 | 同上 |
| CAS レイテンシ | 2 か 3 | 同上 |
| 電源 | 3.3 V | 同上 |

SDRAM の 1 ビットは小さなコンデンサで、電荷は数十 ms で漏れる。**リフレッシュ**の命令を送ると、SDRAM は中で 1 行を読んで書き直す。
4096 回で一巡するので、64 ms ÷ 4096 = **15.625 µs (マイクロ秒) に 1 回**送り続ける。

### 命令

命令は `CS#`・`RAS#`・`CAS#`・`WE#` の 4 本の組で、クロックの立ち上がりで読まれる。この題で使うのは 7 つ。

| 命令 | CS# RAS# CAS# WE# | 番地の線に載せる物 | すること |
| --- | --- | --- | --- |
| NOP | 0 1 1 1 | — | 何もしない |
| PRECHARGE | 0 0 1 0 | A10 = 1 で全バンク | 開いている行を閉じる |
| REFRESH | 0 0 0 1 | — | 1 行を書き直す |
| MODE | 0 0 0 0 | 設定の値 | モードレジスタに書く |
| ACTIVE | 0 0 1 1 | バンクと行 | 行を開く |
| READ | 0 1 0 1 | バンクと列。A10 = 1 で読んだあと自動で閉じる | 1 語読む |
| WRITE | 0 1 0 0 | 同上 | 1 語書く |

1 語を読むには、ACTIVE で行を開き、READ で列を言う。番地を 2 回に分けて送るので、番地の線は 11 本で済む。

### 待つ時間

DS226 には、命令の間の待ち時間の表が無い。そこで、同じ構成 (512 K 語 × 4 バンク × 32 ビット) の一般の品
Winbond W9864G2JH の一番遅い等級 (-7) の値を借りた。**GW2AR-18 の中の石がこの品かは未確認**。
27 MHz の 1 クロックは 37.04 ns で、どの待ちも 1〜2 クロックで足りる。コントローラは 1 クロックずつ余分に待つ。

| 待ち | 資料の値 | 27 MHz のクロック数 | コントローラの値 |
| --- | --- | --- | --- |
| 電源を入れてから最初の命令まで | 200 µs | 5400 | 8192 (303 µs) |
| PRECHARGE → 次の命令 (tRP) | 20 ns | 1 | 2 |
| REFRESH → 次の命令 (tRC) | 65 ns | 2 | 3 |
| MODE → 次の命令 (tRSC) | 2 クロック | 2 | 3 |
| ACTIVE → READ・WRITE (tRCD) | 20 ns | 1 | 2 |
| WRITE → 次の ACTIVE (tWR + tRP) | 2 クロック + 20 ns | 3 | 5 |
| リフレッシュの間隔 | 15.625 µs 以下 | 421 以下 | 400 (14.8 µs)。読み書きの途中なら終わるまで待つ |

## コントローラ

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/plantuml/03-sdram-20k.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam state {
  BackgroundColor #FFF8E1
}
title 図1 初期化 (上の 4 つ) を 1 回通り、あとは IDLE から読み書きとリフレッシュに出て戻る

state "WAIT\n8192 クロック待つ" as W
state "PRE\n全バンクを閉じる" as P
state "REF\nリフレッシュ" as R
state "MODE\nモードレジスタ" as M
state "IDLE" as I
state "ACT\n行を開く" as A
state "RW\nREAD か WRITE" as RW
state "RDWAIT\nデータを取る" as RD

[*] --> W
W --> P
P --> R
R --> R : 初期化では 8 回
R --> M : 8 回済んだ
M --> I
I --> R : 400 クロックごと
R --> I : 初期化のあと
I --> A : req
A --> RW
RW --> I : 書いた
RW --> RD : 読む
RD --> I
@enduml
```

</details>

状態の間には NOP を 1〜3 クロック挟む (`S_GAP`。図では省いた)。

```verilog
// SDR SDRAM の小さなコントローラ。1 回の読み書きは 1 語 (32 ビット)。CAS レイテンシ 2、バースト 1。
// 命令は clk の立ち上がりで出す。SDRAM へ送るクロックは最上位で clk を反転した物にするので、
// SDRAM は命令の真ん中 (clk の立ち下がり) で読む
module sdram_ctrl #(
    parameter integer T_INIT   = 8192,   // 電源を入れてからの待ち (クロック数)。27 MHz で 303 µs (200 µs 以上)
    parameter integer REF_CLKS = 400,    // リフレッシュの間隔 (クロック数)。27 MHz で 14.8 µs (15.625 µs 以下)
    parameter integer RD_LAT   = 2       // READ を出してからデータを取るまでのクロック数
) (
    input             clk,
    input             rst,
    // 使う側
    input             req,       // 1 にして待つ。ack が 1 になったクロックで下ろす
    input             we,        // 1 = 書く、0 = 読む
    input      [20:0] addr,      // {バンク 2, 行 11, 列 8}。1 語 32 ビットで 2 097 152 語
    input      [31:0] wdata,
    output reg [31:0] rdata,
    output reg        ack,       // 終わったクロックだけ 1
    output            ready,     // 初期化が済んだ
    // SDRAM
    output            cke,
    output reg [3:0]  cmd,       // {cs_n, ras_n, cas_n, we_n}
    output reg [1:0]  ba,
    output reg [10:0] a,
    output     [3:0]  dqm,
    output reg [31:0] dq_o,
    output reg        dq_oe,
    input      [31:0] dq_i
);
    localparam [3:0] C_NOP = 4'b0111, C_PRE = 4'b0010, C_REF = 4'b0001, C_MODE = 4'b0000,
                     C_ACT = 4'b0011, C_READ = 4'b0101, C_WRITE = 4'b0100;
    // モードレジスタ: バースト 1 (A2-A0 = 000)、順番どおり (A3 = 0)、CAS レイテンシ 2 (A6-A4 = 010)
    localparam [10:0] MODE = 11'b000_0010_0000;

    localparam [3:0] S_WAIT = 4'd0, S_PRE = 4'd1, S_REF = 4'd2, S_MODE = 4'd3, S_IDLE = 4'd4,
                     S_ACT = 4'd5, S_RW = 4'd6, S_RDWAIT = 4'd7, S_GAP = 4'd8;

    localparam integer IW = $clog2(T_INIT);
    localparam integer RW = $clog2(REF_CLKS);

    reg [3:0]    state;
    reg [3:0]    next;       // S_GAP のあとに行く状態
    reg [2:0]    gap;        // S_GAP で NOP を出す残りのクロック数
    reg [IW-1:0] icnt;       // 電源を入れてからの待ち
    reg [3:0]    nref;       // 初期化のリフレッシュの残り
    reg [RW-1:0] rcnt;       // リフレッシュの間隔
    reg          ref_due;    // リフレッシュの番が来た
    reg          init_done;

    assign cke   = 1'b1;
    assign dqm   = 4'b0000;
    assign ready = init_done;

    wire rtick = (rcnt == REF_CLKS[RW-1:0] - 1'b1);

    always @(posedge clk)
        if (rst) begin
            state <= S_WAIT; next <= S_WAIT; gap <= 3'd0;
            icnt <= {IW{1'b0}}; nref <= 4'd8; rcnt <= {RW{1'b0}};
            ref_due <= 1'b0; init_done <= 1'b0;
            cmd <= C_NOP; ba <= 2'b00; a <= 11'd0;
            dq_o <= 32'd0; dq_oe <= 1'b0; rdata <= 32'd0; ack <= 1'b0;
        end else begin
            cmd   <= C_NOP;          // 何も言わなければ NOP
            dq_oe <= 1'b0;
            ack   <= 1'b0;

            rcnt <= rtick ? {RW{1'b0}} : rcnt + 1'b1;
            if (rtick) ref_due <= 1'b1;

            case (state)
                S_WAIT:                              // 1. 電源を入れてから 200 µs 以上、NOP のまま待つ
                    if (icnt == T_INIT[IW-1:0] - 1'b1) state <= S_PRE;
                    else icnt <= icnt + 1'b1;
                S_PRE: begin                         // 2. 全部のバンクをプリチャージ (A10 = 1)
                    cmd <= C_PRE; a <= 11'b100_0000_0000;
                    gap <= 3'd1; next <= S_REF; state <= S_GAP;
                end
                S_REF: begin                         // 3. リフレッシュ。初期化では 8 回、そのあとは番が来るたびに 1 回
                    cmd <= C_REF; ref_due <= 1'b0;
                    rcnt <= {RW{1'b0}};          // 間隔はここから数え直す
                    gap <= 3'd2; state <= S_GAP;
                    if (init_done) next <= S_IDLE;
                    else begin
                        nref <= nref - 4'd1;
                        next <= (nref == 4'd1) ? S_MODE : S_REF;
                    end
                end
                S_MODE: begin                        // 4. モードレジスタに書く
                    cmd <= C_MODE; ba <= 2'b00; a <= MODE;
                    gap <= 3'd2; next <= S_IDLE; state <= S_GAP;
                    init_done <= 1'b1;
                end
                S_IDLE:
                    if (ref_due) state <= S_REF;
                    else if (req && !ack) state <= S_ACT;
                S_ACT: begin                         // 行を開く
                    cmd <= C_ACT; ba <= addr[20:19]; a <= addr[18:8];
                    gap <= 3'd1; next <= S_RW; state <= S_GAP;
                end
                S_RW: begin                          // 列を言って読むか書く。A10 = 1 で、終わったら自動でプリチャージ
                    ba <= addr[20:19]; a <= {3'b100, addr[7:0]};
                    if (we) begin
                        cmd <= C_WRITE; dq_o <= wdata; dq_oe <= 1'b1;
                        ack <= 1'b1;
                        gap <= 3'd3; next <= S_IDLE; state <= S_GAP;
                    end else begin
                        cmd <= C_READ;
                        gap <= RD_LAT[2:0] - 3'd1; next <= S_RDWAIT; state <= S_GAP;
                    end
                end
                S_RDWAIT: begin                      // READ を出した RD_LAT クロックあと。ここでデータを取る
                    rdata <= dq_i; ack <= 1'b1;
                    gap <= 3'd1; next <= S_IDLE; state <= S_GAP;
                end
                default:                             // S_GAP: NOP を gap クロック出す
                    if (gap == 3'd1) state <= next;
                    else gap <= gap - 3'd1;
            endcase
        end
endmodule
```

- **初期化**は、待つ → 全バンクの PRECHARGE → REFRESH を 8 回 → MODE の順。MODE に載せる `0x020` は、バースト 1・CAS レイテンシ 2
- **READ・WRITE は A10 = 1** で出す。読み書きのあと SDRAM が自分で行を閉じるので、PRECHARGE を送らずに済む
- **リフレッシュ**は 400 クロックごとに `ref_due` を立て、`S_IDLE` に戻ったときに先に済ませる。読み書きは途中で切らない
- 線 `dq` を FPGA が出すのは WRITE の 1 クロックだけ (`dq_oe`)。あとは SDRAM が出すか、だれも出さない

### クロックを半分ずらす

SDRAM は自分のクロックの立ち上がりで命令を読む。FPGA の命令は `clk` の立ち上がりで変わるので、同じクロックを送ると、
変わる瞬間に読まれてしまう。そこで **SDRAM には `clk` を反転して送る** (`O_sdram_clk = ~clk`)。
SDRAM は命令の真ん中 (前後に 18.5 ns ずつ) で読む。Sipeed の例 (`nestang/src/sdram.v`) も 180° ずれたクロックを使う。

読むときも同じずれが効く。CAS レイテンシ 2 は「READ を読んだクロックの 2 つあとのクロックでデータが読める」という意味で、
データは 1 つあとのクロックから 6 ns 後に出始める。FPGA から見ると、**READ を出したクロックの 2 つあとの立ち上がり**でちょうど取れる (図2)。

## 最上位

`mem_test` (`sim/03-sdram-20k-test.v`) は、全部の番地に番地から作った値 (`{番地の下 11 ビットを 0x5A5 で裏返した物, 番地}`) を書き、
書き終えてから読み戻して比べる。終わったら LED を点け、UART で `PASS` か `FAIL` を 1 秒ごとに送る (送り方は `sim/03-sdram-20k-top.v` の後半。ここでは省く)。

```verilog
// Tang Nano 20K に載せる最上位。パッケージの中の SDRAM を全部書いて読み戻し、LED と UART で合否を出す。
// O_sdram_… と IO_sdram_dq は決まった名前で、制約ファイルにピンの番号を書かない (道具が名前で中の配線につなぐ)
module top #(
    parameter integer CLK_HZ = 27_000_000,
    parameter integer N_LOG2 = 21,
    parameter [20:0]  STEP   = 21'd1,
    parameter integer T_INIT = 8192,
    parameter integer REF_CLKS = 400,
    parameter integer RD_LAT = 2
) (
    input         clk,           // 4 番ピン。ボードの 27 MHz
    input         btn,           // 88 番ピン。ボードの押しボタン S1 (押すと 1)。押すと試験をやり直す
    output        txd,           // 69 番ピン。FPGA → PC (ボードの USB シリアル)
    output [2:0]  led_n,         // 15・16・17 番ピン。ボードの LED (0 で点く)。合格・不合格・試験中
    output        O_sdram_clk,
    output        O_sdram_cke,
    output        O_sdram_cs_n,
    output        O_sdram_ras_n,
    output        O_sdram_cas_n,
    output        O_sdram_wen_n,
    output [3:0]  O_sdram_dqm,
    output [10:0] O_sdram_addr,
    output [1:0]  O_sdram_ba,
    inout  [31:0] IO_sdram_dq
);
    // 電源を入れた直後の 15 クロックと、ボタンを押している間をリセットにする (初期値から始まる。2-18)
    reg [3:0] por;
    reg [1:0] btn_s;
    initial begin
        por   = 4'd0;
        btn_s = 2'b00;
    end
    always @(posedge clk) begin
        btn_s <= {btn_s[0], btn};                  // ボタンは 2 段で受ける (9-2)
        if (btn_s[1])        por <= 4'd0;
        else if (por != 4'hf) por <= por + 4'd1;
    end
    wire rst = (por != 4'hf);

    wire        req, we, ack, ready, done, fail;
    wire [20:0] addr;
    wire [31:0] wdata, rdata, dq_o;
    wire        dq_oe;
    wire [3:0]  cmd;
    wire [21:0] errors;

    mem_test #(.N_LOG2(N_LOG2), .STEP(STEP)) u_test (
        .clk(clk), .rst(rst), .ready(ready), .req(req), .we(we), .addr(addr),
        .wdata(wdata), .rdata(rdata), .ack(ack), .done(done), .fail(fail), .errors(errors));

    sdram_ctrl #(.T_INIT(T_INIT), .REF_CLKS(REF_CLKS), .RD_LAT(RD_LAT)) u_ctrl (
        .clk(clk), .rst(rst), .req(req), .we(we), .addr(addr), .wdata(wdata), .rdata(rdata),
        .ack(ack), .ready(ready),
        .cke(O_sdram_cke), .cmd(cmd), .ba(O_sdram_ba), .a(O_sdram_addr), .dqm(O_sdram_dqm),
        .dq_o(dq_o), .dq_oe(dq_oe), .dq_i(IO_sdram_dq));

    assign {O_sdram_cs_n, O_sdram_ras_n, O_sdram_cas_n, O_sdram_wen_n} = cmd;
    assign IO_sdram_dq = dq_oe ? dq_o : 32'bz;
    assign O_sdram_clk = ~clk;      // 半クロックずらす。SDRAM は命令とデータの真ん中で読む

    assign led_n = ~{!done, done && fail, done && !fail};
    // (このあと、done になったら uart_tx (7-1) で "PASS" か "FAIL" を 1 秒ごとに送る)
endmodule
```

制約ファイルに書くのは、外に出ているピンだけ。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "btn" 88;
IO_PORT "btn" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "txd" 69;
IO_PORT "txd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "led_n[0]" 15;
IO_PORT "led_n[0]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[1]" 16;
IO_PORT "led_n[1]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[2]" 17;
IO_PORT "led_n[2]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
```

- **`O_sdram_clk`・`IO_sdram_dq` などは決まった名前**で、`IO_LOC` を書かない。nextpnr が最上位のポートの名前を見て、パッケージの中の配線につながる場所に置く
  (場所の表は Apicula が持っている)。名前を 1 字でも変えると、ただの外のピンとして空いた場所に置かれる
- 20K のボタンは**押すと 1** (9K と逆。8-25)。LED は 0 で点く。4 番・88 番・69 番・15〜17 番は Sipeed の例の制約ファイルと同じ番号
- 全部の語を回すと、1 語あたり書き 7・読み 8 クロックにリフレッシュの分を足して 15.1 クロック。2 097 152 語で **約 1.17 s** かかる (計算値)。
  最初に書いた語を読むのは約 0.55 s 後で、リフレッシュが止まっていれば消えている長さ

## 動かす

```bash
# WSL2 の bash
yosys -p "read_verilog top.v sdram_ctrl.v mem_test.v uart_tx.v; synth_gowin -family gw2a -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

4 行目の書き込みは**未実行**。書き込むと「試験中」の LED (17 番) が 1 秒ほど点き、消えると「合格」(15 番) か「不合格」(16 番) が点く。
PC の端末 (8-26 と同じ打ち方、115 200 bps) には `PASS` か `FAIL` が 1 秒ごとに出る。S1 を押すとやり直す。

配置配線の出力に、次の警告が 1 つ出る。

```text
Warning: Failed to route net 'u_ctrl.clk' from X0Y27/CLK0 to X54Y10/A1 using dedicated routing.
```

`~clk` を作る LUT へ、クロックが専用の配線でなく普通の配線で届く、という知らせ。反転したクロックは数 ns 遅れて SDRAM に着く (見積り。測っていない)。
27 MHz では前後に 18.5 ns の余裕があるので、この題ではそのままにした。クロックを上げるなら、PLL で位相をずらしたクロックを作る (8-10)。

## 見えるはずの命令の並び

シミュレーションの時刻を写した。1 語を読む 1 回ぶんで、ACTIVE を出した `clk` の立ち上がりを 0 s とした。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/logic/03-sdram-20k.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 ACTIVE の 2 クロックあとに READ、その 2 クロックあと (X2) にデータを取る
device: generic
time: 30ns/div
start: -40ns
signals:
  CLK:    pattern 10 bit 18.5185ns from -37.037ns repeat
  SCLK:   pattern 01 bit 18.5185ns from -37.037ns repeat
  RAS_N:  pattern 10111111 bit 37.037ns from -37.037ns
  CAS_N:  pattern 11101111 bit 37.037ns from -37.037ns
  WE_N:   high
  DQ_OUT: edges -40ns=0 135.63ns=1 169.67ns=0
  ACK:    edges -40ns=0 148.15ns=1 185.19ns=0
cursors: [92.59ns, 148.15ns]
```

</details>

- `SCLK` は SDRAM へ行くクロック (`clk` の反転)。SDRAM は `SCLK` の立ち上がりで読むので、ACTIVE (`RAS_N` = 0) を 18.5 ns、READ (`CAS_N` = 0) を 92.6 ns (X1) で読む
- `DQ_OUT` は SDRAM がデータを出している間 (モデルの値。READ を読んだ次の `SCLK` から 6 ns 後に出し、その次の `SCLK` から 3 ns 後に離す)
- X2 (148.15 ns) が、FPGA がデータを取る `clk` の立ち上がり。`DQ_OUT` が 1 になって 12.5 ns 後、0 に戻る 21.5 ns 前で、前後に余裕がある
- X1 から X2 まで 55.56 ns = 1.5 クロック。CAS レイテンシ 2 のうち半クロックは、クロックを反転したぶんで先に過ぎている

## 電池で動かす

図3 は、書き込んだあとの Tang Nano 20K を単 3 電池 3 本 (4.5 V) で動かす配線。合否はボードの上の LED で見るので、書き込んだあとは USB を抜いてよい。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/breadboard/03-sdram-20k.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図3 Tang Nano 20K を単 3 電池 3 本で動かす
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

## 見るべき値

シミュレーションの値と計算値に、実機で FPGA の中から読めた値を添えた (2026-12-16、下の「実機での結果」)。空の欄は測って書く。

| 見る所 | シミュレーション・計算値 | 実機 (測って書く) |
| --- | --- | --- |
| 「試験中」の LED が点いている時間 | 約 1.17 s (計算値。15.1 クロック × 2 097 152 語 ÷ 27 MHz) | 約 1.18 s (31 738 515 クロックと数えた。LED は見ていない) |
| 結果の LED | 「合格」(15 番) が点く | |
| UART (115 200 bps) | `PASS` が 1 秒ごと | `PASS` が届いた (間隔は測っていない) |
| 違った語の数 | 0 | 0 |
| 初期化にかかる時間 | 305 µs | — |
| リフレッシュの間隔の最大 | 15.11 µs (15.625 µs 以下) | — |
| 使った量 | LUT4 357・ALU 132・DFF 220 (nextpnr の数え方) | — |
| クロックの最高の周波数 | 230.68 MHz (nextpnr の見積り。27 MHz で PASS) | — |

`FAIL` が出たら、書き込みの命令が SDRAM に届いているかと、READ からデータを取るまでのクロック数 (`RD_LAT`) を見る。
手元の 20K では、取るのを 1 クロック遅らせても `PASS` になった (下の「実機での結果」)。**`PASS` が出ても、取る時刻が正しいとは言い切れない。**

## シミュレーションでの確かめ

Icarus Verilog 12.0 と Verilator 5.042 で走らせた。合成は Yosys 0.70+16、配置配線は nextpnr-himbaechel 0.11.1-179、ビットストリームは gowin_pack (Apicula 0.37.dev29)。
置き場は `sim/03-sdram-20k-ctrl.v`・`-test.v`・`-top.v`・`.cst`、モデル `-model.v`、試験台 `-tb.v`、場所を調べる `-sipcheck.py` (送信は 7-1 の `sim/01-uart-tx.v`)。

モデルは命令を読んで配列を読み書きし、初期化の順 (200 µs の待ち・PRECHARGE・REFRESH 8 回・MODE) と、上の表の待ち時間・リフレッシュの間隔を自分で調べて、破った数を数える。
試験は語数を減らし、番地を飛ばして 4 バンク全部に当てた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`) | 警告 0 件 | 0 件 | 合った |
| 4096 語 (番地は 2049 飛び) | `PASS`、違った語 0、破った決まり 0 件 | 同じ。初期化 305.0 µs、リフレッシュ 196 回 (うち初期化 8 回) | 合った |
| 65 536 語 (番地は 33 飛び) | `PASS` | `PASS`。破った決まり 0 件、間隔の最大 15.112 µs | 合った |
| 1 語あたりのクロック数 | 15.1 | 15.1 (書き 7・読み 8 とリフレッシュ) | 合った |
| データを取る時刻 | READ を読んでから 1.5 クロック | 55.56 ns (命令の時刻を書き出して読んだ) | 合った |
| わざと壊す 1: 取るのを 1 クロック遅らせる (`RD_LAT` = 3) | `FAIL` になる | `FAIL`、4096 語とも違う | 合った |
| わざと壊す 2: リフレッシュを 430 クロックごとにする | モデルが破った決まりを言う | 174 件 (間隔の最大 16.223 µs)。412 クロックなら 0 件 (15.556 µs) | 合った |
| 合成・配置配線 | 通る | 通った。LUT4 357・ALU 132・DFF 220、230.68 MHz | 合った |
| SDRAM の 55 本の場所 | Apicula の表どおり | 55 本とも表どおりの場所 (`pnr.json` を表と比べた)。違う 0 本 | 合った |
| `gowin_pack` | `.fs` ができる | 4,618,824 バイト | 合った |

開いた道具だけで SDRAM まで通した例は、調べた範囲では見つからなかった (Apicula の `doc/sdram.md` は「開いた道具では決まった名前が使えない」と書いたままだが、今の nextpnr は名前で置く)。
**道具が線を置いたことと、SDRAM が動くことは別**で、後ろは実機でしか分からない。

## 実機での結果

2026-12-16 に、Tang Nano 20K で自動の実機テスト ([`tests/fpga-hw/`](../../tests/fpga-hw/README.md)、`npm run fpga:hw -- 15-3`) を走らせた。ビットストリームは開いた道具だけで作った。
本文の `top` に全部の語の試験を繰り返させた。書く値は番地だけで決まるので、1 回ごとにバンクの線を 1 本裏返し、前の回に書いた中身を読んで合格しないようにした。

| 回路 | 期待 | 実機 |
| --- | --- | --- |
| 本文のまま | 2 097 152 語とも合って `PASS` | `PASS`、違った語 0。1 回 31 738 515 クロックで、モデルと同じ |
| 書き込みの命令を抜く | `FAIL` | 全部の回が `FAIL` |
| 取るのを 1 クロック遅らせる (`RD_LAT` = 3) | `FAIL` (モデルでは全部の語が違う) | **全部の語が正しく読めた**。1 回のクロック数が 33 849 648 に増えただけ |
| 初期化のあとのリフレッシュを抜く | 中身が消えて `FAIL` | **`PASS`** |

この試験は、書いてから読むまでが約 0.6 秒しかない。`PASS` だけでは、リフレッシュと読む時刻が正しい証拠にならない。そこで、次の 2 つを足した。

**書いてから待って、読む** (2026-12-17、`npm run fpga:hw -- 15-3-wait`)。全部の語を書き、待ち、読み戻して、違った語を数えた。リフレッシュ無しは 5 回試した幅。

| 待つ時間 | リフレッシュあり | リフレッシュ無し |
| --- | --- | --- |
| 0〜2 秒 | 0 (0 秒だけ試した) | 0 |
| 4 秒 | — | 0〜1 |
| 8 秒 | — | 13〜31 |
| 16 秒 | — | 305〜576 |
| 32 秒 | — | 4,209〜8,107 |
| 64 秒 | **0** | **45,480〜79,246** (2〜4 %) |

- 消える語の数は回すたびに変わる。この幅から外れても故障ではない。見るのは、待つほど増えることと、リフレッシュありなら 0 のままのこと
- **リフレッシュは効いている。** 止めると数秒で消える語が出始め、続ければ 64 秒たっても 1 語も消えない
- 64 ms は、どのビットも消えないと保証される間隔で、過ぎたらすぐ消える時刻ではない。大半のビットは、室温で 1 分たっても残る。
  保証を守らない回路も、短い試験では動いてしまう。消えるまでの時間は石と温度で変わる

**読む時刻を変える** (同じ試験)。READ から何クロックめの線を読むかを変えて、全部の語を比べた。

| READ から読むまで | 1 クロック | 2 (本文) | 3・4・5 | 6・7 |
| --- | --- | --- | --- | --- |
| 違った語 | 全部 | 0 | 0 | 全部 |

- SDRAM が 1 語を出すのは 1 クロックの間だけなのに、5 クロックめまで読めた。**SDRAM が線を離したあとも、線に値がしばらく残る** (3 クロックで約 110 ns) と考えると合う。
  モデルは離した線をすぐ値の無い状態 (Z) にするので、違いが出た。残る長さは保証されないので、本文の `RD_LAT` = 2 を変えない

確かめていない物: 反転したクロックの遅れ、中の石の型番と待ち時間の本当の値、温度や電源を変えたときの余裕、LED の光。

## 出典

自作。命令を状態機械で順に出す形は SDR SDRAM のコントローラの定番で、クロックを 180° ずらす考え方は Sipeed の
[TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example/blob/main/nestang/src/sdram.v) (`nestang/src/sdram.v`) と同じ。コードは写していない。

- SDRAM の構成・リフレッシュ・CAS レイテンシ: Gowin の [DS226 (GW2AR のデータシート)](https://cdn.gowinsemi.com.cn/DS226E.pdf) の 2.2.1
- 命令の表・初期化の手順・待ち時間: Winbond の [W9864G2JH のデータシート](https://www.winbond.com/resource-files/w9864g2jh_a03.pdf) (同じ構成の一般の品。中の石がこの品かは未確認)
- 決まった名前と場所の表: [Apicula](https://github.com/YosysHQ/apicula/blob/master/apycula/chipdb_builder.py) の `chipdb_builder.py` の `SDRAM_PARAMS` と [doc/sdram.md](https://github.com/YosysHQ/apicula/blob/master/doc/sdram.md)
- 名前で置く仕組み: [nextpnr](https://github.com/YosysHQ/nextpnr/blob/master/himbaechel/uarch/gowin/cst.cc) の `himbaechel/uarch/gowin/cst.cc` (`add_sip_constraints`)
- クロック・ボタン・LED・UART のピン: Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example/blob/main/uart/src/top.cst) の制約ファイルと [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
