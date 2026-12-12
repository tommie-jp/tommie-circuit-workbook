---
book: fpga
chapter: 15
id: 15-2
title: 9K の PSRAM を読み書きする — パッケージの中の 64 Mbit のメモリ
tier: 200
source: 自作
board: BB
device: FPGA
---

# 15-2 9K の PSRAM を読み書きする — パッケージの中の 64 Mbit のメモリ

> [!WARNING]
> **この題は実機で組んでいない。** コントローラは Verilator の lint を通し、自作の PSRAM のモデルと突き合わせる試験を通した。
> 合成・配置配線・ビットストリーム作りも手元の PC で通し、PSRAM の 26 本の線がパッケージの中の決まった場所に置かれたことまで確かめた。
> **書き込みと、本物の PSRAM が読み書きできるかは確かめていない。** モデルは一般の HyperRAM の資料から自分で書いた物で、
> 9K の中の石の資料 (Winbond W955D8MBYA と言われている) は手に入らなかった。**レイテンシの設定の値が中の石で通るかは未確認**。

Tang Nano 9K の FPGA (GW1NR-9) は、パッケージの中に **PSRAM** を 2 個抱えている。1 個 32 Mbit で、合わせて 64 Mbit。
ブロック RAM (468 kbit) の約 140 倍ある。PSRAM は中身が DRAM で、リフレッシュを自分でやる。使う側は 15-3 の SDRAM のようにリフレッシュを送らなくてよい。

そのかわり線が少ない。データは 8 本だけで、命令も番地もデータもこの 8 本に順に載せる。しかも**クロックの立ち上がりと立ち下がりの両方**で 1 バイトずつ送る (DDR)。
この題では、2 個のうち 1 個に 16 ビット × 2 097 152 語を全部書いて読み戻す、小さなコントローラを自作する。

Analog Discovery 3 は入れない (PSRAM の線はパッケージの中でつながっていて、ピンが外に出ていない)。実体配線図は、ボードを電池で動かす配線 (図2) だけを描く。
画面の図は、シミュレーションの時刻で描いた 1 回の読み出し (図1) にする。

## PSRAM の中身

| 項目 | 値 | 出所 |
| --- | --- | --- |
| 容量 | 32 Mbit × 2 個 | Gowin の DS117 |
| データの線 | 1 個あたり 8 本。両方の変わり目で送る (DDR) | 同上 |
| ストローブ | RWDS (読み書き兼用)。1 個に 1 本 | 同上 |
| クロック | 166 MHz まで | 同上 |
| 電源 | 1.8 V。つながる IO のバンクも 1.8 V | DS117・UG803 |
| 線の名前 | `O_psram_ck[1:0]`・`O_psram_ck_n[1:0]`・`O_psram_cs_n[1:0]`・`O_psram_reset_n[1:0]`・`IO_psram_dq[15:0]`・`IO_psram_rwds[1:0]` | Apicula の表 |

この線の組 (CK と CK#、CS#、RWDS、8 本の DQ) は **HyperRAM** という形のメモリと同じで、9K の PSRAM の公開のコントローラ (zf3/psram-tang-nano-9k) も HyperRAM として扱っている。
DS117 には命令の表が無いので、この題は一般の HyperRAM の資料 (Infineon S27KS0642) の決まりで書いた。

## 1 回のやり取りの形

CS# を下げてから上げるまでが 1 回。CK は止めておいてよく、動かした数だけ進む。

| 順 | CK の番号 | 線に載る物 | だれが出すか |
| --- | --- | --- | --- |
| 1 | 1〜3 | 命令と番地の 48 ビット (6 バイト) | FPGA |
| 2 | 4〜 (3 + レイテンシ − 1) | 何も載らない。PSRAM が行を開くのを待つ | — |
| 3 | 3 + レイテンシ | データ 1 語 (上のバイト、下のバイト)。CK を続ければ次の語 | 書くなら FPGA、読むなら PSRAM |

命令と番地の 48 ビットは、上から順に次の意味を持つ。

| ビット | 意味 | この題の値 |
| --- | --- | --- |
| 47 | 1 = 読む、0 = 書く | — |
| 46 | 0 = メモリ、1 = 設定レジスタ | — |
| 45 | 1 = 番地を順に進める | 1 |
| 44〜16 | 語の番地の上 (3 ビットめから上) | 番地の 20〜3 ビットを下に詰める |
| 15〜3 | 使わない | 0 |
| 2〜0 | 語の番地の下 3 ビット | — |

- **レイテンシ**は、3 番めの CK の立ち上がりからデータの CK の立ち上がりまでの CK の数。設定レジスタ 0 で決まる
- **RWDS** は 3 つの役を持つ。命令と番地の間は PSRAM が出して「レイテンシを 2 倍にする」を知らせ、読むときはデータと一緒に動くストローブ、
  書くときは FPGA が出すマスク (0 のバイトだけ書かれる)
- 電源を入れた直後のレイテンシは石で違う (Infineon の品は 7 クロックの 2 倍)。そこで**最初に設定レジスタ 0 を書いて決める**。
  レジスタへの書き込みはレイテンシが無く、命令と番地 `60 00 01 00 00 00` のすぐあとに値の 2 バイトを続ける

この題が書く値は `0x8FEF`。レイテンシ 3 クロック (ビット 7〜4 = 1110)、いつも 2 倍 (ビット 3 = 1) で、**データは 9 番めの CK** に載る。
いつも 2 倍にしておけば、命令と番地の間の RWDS を見なくて済む。この「3 クロック」の値は zf3 のコントローラが 9K で使っている値と同じ。

## DDR をふつうのフリップフロップで作る

DDR では、データは CK の変わり目の**真ん中**に来るように送る。FPGA のクロックと CK を同じ周波数にすると、
データを半クロックごとに替え、CK を 4 分の 1 周期ずらす必要があり、出口に ODDR、入口に IDDR、ずれたクロックに PLL (8-10) が要る。zf3 のコントローラはこの形で 81 MHz で動く。

この題は逆に**遅く回す**。CK を `clk` の 4 分の 1 (6.75 MHz) にして、CK の 1 周期を 4 つの刻みに分ける。

| 刻み | すること |
| --- | --- |
| 0 | 前半のバイトを載せる (CK は 0) |
| 1 | CK を上げる。PSRAM は前半のバイトを読む |
| 2 | 後半のバイトを載せる |
| 3 | CK を下げる。PSRAM は後半のバイトを読む |

データは CK の変わり目の 1 クロック (37 ns) 前に替わり、1 クロックあとまで保たれる。PSRAM が要る時間は前後 0.6 ns ずつなので足りる。
読むときは、CK を動かした次の刻みで取る。PSRAM のデータは CK の変わり目から 5.5 ns 以内に出るので、37 ns 後には決まっている。
出口も入口も `clk` の立ち上がりで動くふつうのフリップフロップだけで済む。

気を付けるのは、**CS# を下げていられるのは 4 µs (マイクロ秒) まで**ということ。その間 PSRAM は自分のリフレッシュができない。
この題の 1 回は 41 クロック (1.52 µs) で収まる。CK をこれ以上遅くするなら数え直す。

## コントローラ

```verilog
// HyperRAM 形の PSRAM の小さなコントローラ。1 回の読み書きは 1 語 (16 ビット)。片方の石だけを使う。
// CK は clk の 4 分の 1 (27 MHz なら 6.75 MHz)。データは CK の変わり目の 1 クロック前に替えるので、
// 両方の変わり目で送る DDR を、ふつうのフリップフロップだけで作れる (ODDR・IDDR・PLL を使わない)
module psram_ctrl #(
    parameter integer T_INIT = 8192,     // リセットを離してからの待ち (クロック数)。27 MHz で 303 µs (150 µs 以上)
    parameter [15:0]  CR0    = 16'h8FEF, // 設定レジスタ 0 に書く値: レイテンシ 3 クロック、いつも 2 倍
    parameter integer LAT    = 6         // 命令と番地のあと、データまでの CK の数 (3 クロックの 2 倍)
) (
    input             clk,
    input             rst,
    // 使う側
    input             req,       // 1 にして待つ。ack が 1 になったクロックで下ろす
    input             we,        // 1 = 書く、0 = 読む
    input      [20:0] addr,      // 語 (16 ビット) の番地。1 個の石で 2 097 152 語
    input      [15:0] wdata,
    output reg [15:0] rdata,
    output reg        ack,       // 終わったクロックだけ 1
    output            ready,     // 初期化が済んだ
    output reg        rwds_ok,   // 読んだとき、RWDS がデータと一緒に 1 → 0 と動いた
    // PSRAM (1 個ぶん)
    output reg        ck,
    output reg        ck_n,
    output reg        cs_n,
    output reg        reset_n,
    output reg [7:0]  dq_o,
    output reg        dq_oe,
    input      [7:0]  dq_i,
    output reg        rwds_o,
    output reg        rwds_oe,
    input             rwds_i
);
    localparam [2:0] S_RESET = 3'd0, S_WAIT = 3'd1, S_IDLE = 3'd2, S_RUN = 3'd3, S_END = 3'd4;
    localparam [1:0] K_CFG = 2'd0, K_WRITE = 2'd1, K_READ = 2'd2;

    localparam integer IW = $clog2(T_INIT);

    // データを載せる CK の番号 (1 から数える)。命令と番地は 1〜3、設定の値は 4、読み書きのデータは 3 + LAT
    localparam [4:0] N_DATA = 5'd3 + LAT[4:0];

    reg [2:0]    state;
    reg [1:0]    kind;       // 何をしているか
    reg [IW-1:0] icnt;
    reg          init_done;
    reg [1:0]    q;          // CK の 1 周期の中の 4 つの刻み
    reg [4:0]    n;          // 何番めの CK か (0 は CS# を下げたあとの準備)
    reg [47:0]   ca;         // 命令と番地の 6 バイト
    reg [15:0]   wd;
    reg [7:0]    hi;         // 読んだ上のバイト
    reg          rwds_hi;    // 上のバイトのときの RWDS

    assign ready = init_done;

    wire [4:0] last = (kind == K_CFG) ? 5'd4 : N_DATA;   // 最後の CK の番号

    always @(posedge clk)
        if (rst) begin
            state <= S_RESET; kind <= K_CFG; icnt <= {IW{1'b0}}; init_done <= 1'b0;
            q <= 2'd0; n <= 5'd0; ca <= 48'd0; wd <= 16'd0; hi <= 8'd0; rwds_hi <= 1'b0;
            ck <= 1'b0; ck_n <= 1'b1; cs_n <= 1'b1; reset_n <= 1'b0;
            dq_o <= 8'd0; dq_oe <= 1'b0; rwds_o <= 1'b0; rwds_oe <= 1'b0;
            rdata <= 16'd0; ack <= 1'b0; rwds_ok <= 1'b0;
        end else begin
            ack <= 1'b0;
            case (state)
                S_RESET:                             // 1. RESET# を 16 クロック下げてから離す
                    if (icnt == 15) begin
                        reset_n <= 1'b1; icnt <= {IW{1'b0}}; state <= S_WAIT;
                    end else icnt <= icnt + 1'b1;
                S_WAIT:                              // 2. 150 µs 以上待ち、設定レジスタ 0 に書く
                    if (icnt == T_INIT[IW-1:0] - 1'b1) begin
                        kind <= K_CFG;
                        ca   <= 48'h6000_0100_0000;
                        wd   <= CR0;
                        cs_n <= 1'b0; q <= 2'd0; n <= 5'd0; state <= S_RUN;
                    end else icnt <= icnt + 1'b1;
                S_IDLE:
                    if (req && !ack) begin           // 3. 読み書き。命令と番地の 48 ビットを作って CS# を下げる
                        kind <= we ? K_WRITE : K_READ;
                        ca   <= {!we, 1'b0, 1'b1, 11'd0, addr[20:3], 13'd0, addr[2:0]};
                        wd   <= wdata;
                        cs_n <= 1'b0; q <= 2'd0; n <= 5'd0; state <= S_RUN;
                    end
                S_RUN: begin
                    q <= q + 2'd1;
                    case (q)
                        2'd0: begin                  // 前半のバイトを載せる (CK は 0)
                            if (n >= 5'd1 && n <= 5'd3) begin
                                dq_o <= ca[47:40]; dq_oe <= 1'b1;
                            end else if (n == last && kind != K_READ) begin
                                dq_o <= wd[15:8]; dq_oe <= 1'b1;
                            end else
                                dq_oe <= 1'b0;
                            // 書くときは、データの 1 つ前の CK から RWDS を 0 にして出す (0 = この語を書く)
                            rwds_oe <= (kind == K_WRITE && n >= N_DATA - 5'd1);
                            rwds_o  <= 1'b0;
                        end
                        2'd1:                        // CK を上げる。PSRAM は前半のバイトを読む
                            if (n >= 5'd1 && n <= last) begin
                                ck <= 1'b1; ck_n <= 1'b0;
                            end
                        2'd2: begin                  // 後半のバイトを載せる
                            if (n >= 5'd1 && n <= 5'd3) begin
                                dq_o <= ca[39:32]; ca <= {ca[31:0], 16'd0};
                            end else if (n == last && kind != K_READ)
                                dq_o <= wd[7:0];
                            // 読むとき: CK の立ち上がりで出た上のバイトを取る
                            if (kind == K_READ && n == N_DATA) begin
                                hi <= dq_i; rwds_hi <= rwds_i;
                            end
                        end
                        default: begin               // CK を下げる。PSRAM は後半のバイトを読む
                            ck <= 1'b0; ck_n <= 1'b1;
                            if (n == last) state <= S_END;
                            n <= n + 5'd1;
                        end
                    endcase
                end
                default: begin                       // S_END: CK が下がった 1 クロックあとに CS# を上げる
                    q <= q + 2'd1;
                    if (q == 2'd0) begin
                        // 読むとき: CK の立ち下がりで出た下のバイトを取る
                        if (kind == K_READ) begin
                            rdata   <= {hi, dq_i};
                            rwds_ok <= rwds_hi && !rwds_i;
                        end
                        cs_n <= 1'b1; dq_oe <= 1'b0; rwds_oe <= 1'b0;
                    end
                    if (q == 2'd3) begin             // CS# を上げて 3 クロック置く
                        if (kind == K_CFG) init_done <= 1'b1;
                        else ack <= 1'b1;
                        state <= S_IDLE;
                    end
                end
            endcase
        end
endmodule
```

- 初期化は、RESET# を下げて離す → 150 µs 以上待つ → 設定レジスタ 0 に書く、の順
- `rwds_ok` は、読んだとき RWDS がデータと一緒に 1 → 0 と動いたかの印。レイテンシを数え違えていると、ここが合わない

## 最上位

`mem_test16` (`sim/02-psram-9k-test.v`) は 15-3 の `mem_test` の 16 ビット版で、全部の番地に番地から作った値を書き、書き終えてから読み戻して比べる。
`rwds_ok` が 0 の語も不合格に数える。LED と UART の出し方は 15-3 と同じ (`sim/02-psram-9k-top.v`)。PSRAM につなぐ所だけ載せる。

```verilog
    // 0 番の石につなぐ。1 番の石は選ばず (CS# = 1)、クロックも止めておく
    assign O_psram_ck      = {1'b0, ck};
    assign O_psram_ck_n    = {1'b1, ck_n};
    assign O_psram_cs_n    = {1'b1, cs_n};
    assign O_psram_reset_n = {reset_n, reset_n};
    assign IO_psram_dq[7:0]  = dq_oe ? dq_o : 8'bz;
    assign IO_psram_dq[15:8] = 8'bz;
    assign IO_psram_rwds[0]  = rwds_oe ? rwds_o : 1'bz;
    assign IO_psram_rwds[1]  = 1'bz;
```

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "btn_n" 4;
IO_PORT "btn_n" IO_TYPE=LVCMOS18 PULL_MODE=UP;
IO_LOC "txd" 17;
IO_PORT "txd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "led_n[0]" 10;
IO_PORT "led_n[0]" IO_TYPE=LVCMOS18 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[1]" 11;
IO_PORT "led_n[1]" IO_TYPE=LVCMOS18 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[2]" 13;
IO_PORT "led_n[2]" IO_TYPE=LVCMOS18 PULL_MODE=UP DRIVE=8;
```

- **`O_psram_…`・`IO_psram_…` は決まった名前**で、`IO_LOC` を書かない (15-3 と同じ仕組み)。幅も表のとおり 2 個ぶんで宣言し、使わない 1 番の石は CS# を 1 のままにする
- 9K のボタンと LED は PSRAM と同じ **1.8 V のバンク** (BANK3) にあるので、`IO_TYPE=LVCMOS18` と書いた。PSRAM の線に同じ指定を足しても、できるビットストリームは変わらなかった
- 全部の語を回すと、1 語あたり書き・読み合わせて 94 クロック。2 097 152 語で **約 7.3 s** かかる (計算値)

## 動かす

```bash
# WSL2 の bash
yosys -p "read_verilog top.v psram_ctrl.v mem_test16.v uart_tx.v; synth_gowin -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW1N-9C -o top.fs pnr.json
openFPGALoader -b tangnano9k top.fs
```

4 行目の書き込みは**未実行**。書き込むと「試験中」の LED (13 番) が 7 秒ほど点き、消えると「合格」(10 番) か「不合格」(11 番) が点く。
PC の端末 (8-26 と同じ打ち方) には `PASS` か `FAIL` が 1 秒ごとに出る。ボタン (4 番) を押すとやり直す。

`FAIL` のときは、まずレイテンシを疑う。`LAT` を 1 つずつ変えて試すか、`CR0` を `0x8F1F` (6 クロックの 2 倍) にして `LAT` を 12 にする。
それでも合わなければ、開いた道具をやめて Gowin の IDE の PSRAM の IP (DS117 が挙げる IPUG943) を使う道がある。IP は中身が読めないが、メーカーが中の石に合わせてある。

## 見えるはずの 1 回の読み出し

シミュレーションの時刻を写した。CS# を下げた時刻を 0 s とした。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/logic/02-psram-9k.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図1 命令と番地を 3 クロックで送り、3 番めから 6 クロックあと (X2) にデータが出る
device: generic
time: 200ns/div
start: -200ns
signals:
  CS_N:    edges -200ns=1 0ns=0 1518.5ns=1
  CK:      edges -200ns=0 222.2ns=1 296.3ns=0 370.4ns=1 444.4ns=0 518.5ns=1 592.6ns=0 666.7ns=1 740.7ns=0 814.8ns=1 888.9ns=0 963.0ns=1 1037.0ns=0 1111.1ns=1 1185.2ns=0 1259.3ns=1 1333.3ns=0 1407.4ns=1 1481.5ns=0
  RWDS:    edges -200ns=0 5.5ns=1 598.1ns=0 1412.9ns=1 1487ns=0
  DQ_HOST: edges -200ns=0 185.2ns=1 629.6ns=0
  DQ_MEM:  edges -200ns=0 1412.9ns=1 1524ns=0
cursors: [518.5ns, 1407.4ns]
```

</details>

- `DQ_HOST` は FPGA が、`DQ_MEM` は PSRAM (モデル) がデータの線を出している間。命令と番地は CK の 1〜3 番め、読んだデータは 9 番めに載る
- X1 が 3 番めの CK の立ち上がり、X2 が 9 番めの立ち上がり。ΔX (Δ はデルタ) = 888.9 ns は CK の 6 周期で、レイテンシ 3 クロックの 2 倍
- `RWDS` は、命令と番地の間は 1 (2 倍の知らせ)、待ちの間は 0、データが出ると 1 → 0 と動く。コントローラは X2 の 37 ns 後に上のバイト、CK を下げた 37 ns 後に下のバイトを取る

## 電池で動かす

図2 は、書き込んだあとの Tang Nano 9K を単 3 電池 3 本 (4.5 V) で動かす配線。結果はボードの上の LED で見るので、書き込んだあとは USB を抜いてよい。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/breadboard/02-psram-9k.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 Tang Nano 9K を単 3 電池 3 本で動かす
board: full
parts:
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  U1: tang-nano-9k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  D1: schottky c1 c5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - -t32 -- a32 black
```

</details>

- 電池の + は 1 列 (`a1`) へ入れ、ショットキーダイオード D<sub>1</sub> (1N5819。`c1` がアノード、帯の側のカソードが `c5`) を通して
  上の + レール (`a5` から) へ。+ レールからボードの `5V` (31 番ピン、27 列) へ赤の線を下ろす。
  電池の − は上の − レールへ、ボードの `GND` (26 番ピン、32 列) も − レールへ
- **D<sub>1</sub> は、USB のケーブルと電池を同時につないだとき、USB の 5 V が電池へ流れ込むのを止める** (01-circuits 11-11 で Pico 2 の VSYS に入れたのと同じ考え)。
  電池の 4.5 V は D<sub>1</sub> で 0.3 V ほど下がり、`5V` には約 4.2 V が入る (計算値)。USB をつなぐと USB の 5 V のほうが高いので、ボードは USB から電気を取る
- ボードは 10 列から挿し、左の 1〜9 列を電池と D<sub>1</sub> に空ける。USB-C のケーブルは書き込みのとき (図の左) だけ要る
- **`5V` のピンから入れた電気でボードが動くか、4.2 V でボードの中の電源 (3.3 V ほか) が出るかは確かめていない** (ボードの回路図を読めていない)。
  動かないときは、ニッケル水素電池 4 本 (4.8 V) に替えるか、USB-C から給電する
- ブレッドボードを流れるのはボードの電流 (100 mA 前後の見込み。測っていない) だけで、板の範囲 (1 穴 200 mA・全体 500 mA) に収まる

## 見るべき値

シミュレーションの値と計算値。実機では測っていない。

| 見る所 | シミュレーション・計算値 | 実機 (測って書く) |
| --- | --- | --- |
| 「試験中」の LED が点いている時間 | 約 7.3 s (計算値。94 クロック × 2 097 152 語 ÷ 27 MHz) | |
| 結果の LED | 「合格」(10 番) が点く | |
| UART (115 200 bps) | `PASS` が 1 秒ごと | |
| CK の周波数 | 6.75 MHz (27 MHz ÷ 4) | — |
| CS# を下げている時間 | 1.52 µs (4 µs 以下) | — |
| 初期化にかかる時間 | 305 µs | — |
| 使った量 | LUT4 441・ALU 134・DFF 226 (nextpnr の数え方) | — |
| クロックの最高の周波数 | 131.79 MHz (nextpnr の見積り。27 MHz で PASS) | — |

## シミュレーションでの確かめ

Icarus Verilog 12.0 と Verilator 5.042 で走らせた。合成は Yosys 0.70+16、配置配線は nextpnr-himbaechel 0.11.1-63、ビットストリームは gowin_pack (Apicula 0.35.dev3)。
置き場は `sim/02-psram-9k-ctrl.v`・`-test.v`・`-top.v`・`.cst`、モデル `-model.v`、試験台 `-tb.v` (送信は 7-1 の `sim/01-uart-tx.v`、場所を調べるのは 15-3 の `sim/03-sdram-20k-sipcheck.py`)。

モデルは命令と番地を両方の変わり目で読み、設定レジスタ 0・書き込み (RWDS のマスクつき)・読み出しを真似る。待ち (150 µs)・CS# の時間 (4 µs)・データの前後の時間 (0.6 ns)・CK# が CK の逆かを調べて、破った数を数える。
**電源を入れた直後のレイテンシは、コントローラの値とわざと違えてある** (6 クロックの 2 倍)。設定を書けていなければ合わない。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`) | 警告 0 件 | 0 件 | 合った |
| 1024 語 (番地は 2049 飛び) | `PASS`、破った決まり 0 件 | 同じ。設定 1 回・書き 1024・読み 1024 回、1 番の石は動かない | 合った |
| 16 384 語 (番地は 129 飛び)・1024 語 (番地を順に) | `PASS` | どちらも `PASS`、破った決まり 0 件 | 合った |
| 1 語あたりのクロック数 | 94 | 94.0 | 合った |
| データの CK | 9 番め。X1 から 888.9 ns | 3 番めの立ち上がり 518.5 ns、9 番めの立ち上がり 1407.4 ns (変わり目を書き出して読んだ) | 合った |
| わざと壊す 1: 設定を電源直後の値のまま (`CR0` = `0x8F1F`) | `FAIL` になる | `FAIL`、1024 語とも違う | 合った |
| わざと壊す 2: レイテンシを 1 つ少なく数える (`LAT` = 5) | `FAIL` になる | `FAIL`、1024 語とも違う | 合った |
| わざと壊す 3: 1 つ多く数える (`LAT` = 7) | `FAIL` になる | 番地を順に回すと `FAIL` (1023 語)。**番地を 2049 飛びにすると `PASS` と出て見逃す** | 条件つき |
| 2 倍にしない設定 (`CR0` = `0x8FE7`、`LAT` = 3) | `PASS` | `PASS`、1 語あたり 70 クロック | 合った |
| 合成・配置配線 | 通る | 通った。LUT4 441・ALU 134・DFF 226、131.79 MHz | 合った |
| PSRAM の 26 本の場所 | Apicula の表どおり | 26 本とも表どおりの場所 (`pnr.json` を表と比べた)。違う 0 本 | 合った |
| `gowin_pack` | `.fs` ができる | 2,069,320 バイト | 合った |

「わざと壊す 3」が見逃す訳: 1 つ遅く書くと、データは隣の番地に入る (CK を続けると次の語へ進むため)。1 つ遅く読めば隣の番地を読むので、番地が離れていると合ってしまう。
番地を順に回せば、隣の語を次の書き込みが壊すので見つかる。ボードに載せる最上位は番地を順に回す (`STEP` = 1)。

確かめていない事: 書き込み、本物の PSRAM での読み書き、中の石の型番と電源直後の設定、レイテンシ 3 クロックの値が通るか、6.75 MHz の CK で動くか (一般の資料は、CK の下限は CS# を下げていられる時間で決まるとしている。この題は 1.52 µs で収まる)。
**道具が線を置いたことと、PSRAM が動くことは別**で、後ろは実機でしか分からない。

## 出典

自作。コードは写していない。DDR の両方の変わり目を 4 つの刻みに分けて遅く回す形は自分で決めた。
最初に設定レジスタ 0 を書いてレイテンシを決める手順と、レイテンシ 3 クロックの値 (`1110`) は、
[zf3/psram-tang-nano-9k](https://github.com/zf3/psram-tang-nano-9k) の [`psram_controller.v`](https://github.com/zf3/psram-tang-nano-9k/blob/main/src/psram_controller.v) と同じ考え方 (中の石を W955D8MBYA とするのもこのコードの注)。

- PSRAM の構成 (32 Mbit × 2、8 ビット、DDR、RWDS、1.8 V): Gowin の [DS117 (GW1NR のデータシート)](https://cdn.gowinsemi.com.cn/DS117E.pdf) の 2.2.2
- バンクの電圧 (PSRAM につながるバンクは 1.71〜1.89 V): Gowin の [UG803 (GW1NR-9 のピンの資料)](https://cdn.gowinsemi.com.cn/UG803E.pdf)
- 命令と番地の 48 ビット・レイテンシ・設定レジスタ 0・時間の決まり: Infineon の [S27KS0642 のデータシート](https://www.infineon.com/assets/row/public/documents/10/49/infineon-s27kl0642-s27ks0642-hyperram-self-refresh-dram-3-0-v-1-8-v-64-mbit-automotive-e-grade-1-preliminary-datasheet-en.pdf) (一般の HyperRAM。9K の中の石の資料ではない)
- 決まった名前と場所の表: [Apicula](https://github.com/YosysHQ/apicula/blob/master/apycula/chipdb_builder.py) の `chipdb_builder.py` の `SDRAM_PARAMS`。ODDR・IDDR が開いた道具で使えること: Apicula の [Supported primitives](https://github.com/YosysHQ/apicula/wiki/Supported-primitives)
- クロック・ボタン・LED・UART のピン: Sipeed の [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example/blob/main/uart/src/top.cst) の制約ファイルと [Tang Nano 9K のページ](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
