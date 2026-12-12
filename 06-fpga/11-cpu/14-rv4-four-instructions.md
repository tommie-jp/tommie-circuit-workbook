---
book: fpga
chapter: 11
id: 11-14
title: 4 命令の RV32I を自作する — ADDI・LBU・SW・BEQ だけで Hello を出す
tier: 300
source: 自作 (突き合わせる相手の CPU は YosysHQ の PicoRV32、ISC ライセンス。picorv32.v はこのリポジトリに置かない。枠と uart_tx は 11-13・7-1 の物)
board: —
device: SIM
---

# 11-14 4 命令の RV32I を自作する — ADDI・LBU・SW・BEQ だけで Hello を出す

この題は PC の Verilator と iverilog だけで動かす。組まない題なので、実体配線図と Analog Discovery 3 は入れない。
オシロの代わりに、シミュレーションの波形をロジックアナライザの画面の形に描く。

11-13 では、枠 (`rv_frame`) の口に既製の PicoRV32 を差して Hello を出した。この題では、同じ口に**自作の CPU** を差す。
RV32I の命令は 40 個ほどあるが、Hello に要るのは 4 つで足りる。足し算の **ADDI**、1 バイト読む **LBU**、1 語書く **SW**、等しければ飛ぶ **BEQ** である。
4 つだけを実行する CPU を書き、アセンブラで書いた Hello を走らせる。
合っているかは、同じ機械語を PicoRV32 にも走らせ、1 命令ごとの記録を突き合わせて確かめる。

枠・バスの約束・試験台は 11-13 のまま 1 字も替えない。GCC の出した Hello を動かすのは、命令を 8 つに広げる 11-15。

## 決めたこと

| 項目 | 決め | 理由 |
| --- | --- | --- |
| 命令 | ADDI・LBU・SW・BEQ | 数を作る・読む・書く・分かれるの 4 つ。どれか 1 つ欠けても Hello のループが書けない |
| ほかの命令 | 実行せずに止まり、`trap` を 1 にする | 知らない命令を黙って飛ばすと、間違いに気づけない |
| レジスタ | x0〜x31 の 32 本。x0 は読むといつも 0 | RV32I の決まり。0 との比較も、番地 0 からの即値も x0 でできる |
| 番地の作り方 | x0 からの 12 ビットの即値 (−2048〜2047) | 上位の番地を作る LUI が無い。文字列は 2047 番地より下に置き、UART は −8 (0xFFFF_FFF8)。枠の I/O を一番上に置いたのはこのため (11-13) |
| 無条件のジャンプ | `beq zero, zero, 先` | x0 どうしはいつも等しい。JAL の代わりになる |
| 1 命令の進み方 | 取り出し → 実行 → (LBU と SW だけ) メモリの読み書き。状態機械で 1 つずつ | 11-11 の `cpu8` と同じ作り。枠の読み書きは 2 クロックかかるので、命令は 3 クロックか 5 クロック |
| SW の番地 | 語の境 (4 の倍数) だけ。外れたら `trap` | 枠の RAM は語の単位。PicoRV32 も既定では同じ所で止まる |

## 命令の形

RV32I の命令はどれも 32 ビットで、下の 7 ビット (opcode) と 14〜12 ビット (funct3) で種類が決まる。レジスタの番号は、どの形でも同じ場所にある。

| 命令 | 31〜25 | 24〜20 | 19〜15 | 14〜12 | 11〜7 | 6〜0 |
| --- | --- | --- | --- | --- | --- | --- |
| `addi rd, rs1, imm` | imm[11:5] | imm[4:0] | rs1 | 000 | rd | 0010011 |
| `lbu rd, imm(rs1)` | imm[11:5] | imm[4:0] | rs1 | 100 | rd | 0000011 |
| `sw rs2, imm(rs1)` | imm[11:5] | rs2 | rs1 | 010 | imm[4:0] | 0100011 |
| `beq rs1, rs2, 先` | imm[12]・imm[10:5] | rs2 | rs1 | 000 | imm[4:1]・imm[11] | 1100011 |

- 即値は符号つきで、符号はいつも 31 ビットめにある。BEQ の即値は「この命令の番地からの差」で、2 の倍数なので最下位のビットを持たない
- 手で組み立ててみる。`sw a3, -8(zero)` は、−8 が 12 ビットで `1111111 11000`、a3 は x13 (`01101`)、zero は x0 なので
  `1111111 01101 00000 010 11000 0100011` = 0xFED02C23。11-13 の GCC の出力の 0x24 番地と同じ語である
- `beq a3, zero, done` は、0x08 番地から 0x18 番地へ +16 (`0 000000 1000 0` の並べ替え) で `0000000 00000 01101 000 10000 1100011` = 0x00068863

## ブロック図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/plantuml/14-rv4-four-instructions.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 4 命令の rv_cpu の中身。足し算器は「ADDI の結果と番地」「次の PC」の 2 つ

rectangle "PC" as PC #FFF8E1
rectangle "IR (命令)" as IR #FFF8E1
rectangle "切り分け\nopcode・funct3\n即値 I・S・B" as DEC #E8F0FE
rectangle "レジスタ\nx0〜x31" as REG #F3E5F5
rectangle "足し算器 1\na + 即値" as ADD #E6F4EA
rectangle "比べる\na == b" as CMP #E6F4EA
rectangle "足し算器 2\nPC + 4 か PC + 即値" as NPC #E6F4EA
rectangle "addr (番地)" as AD #FFF8E1
rectangle "枠 (rv_frame)\nRAM・UART" as MEM

MEM --> IR : 取り出し
IR --> DEC
DEC --> REG : rs1・rs2・rd
REG --> ADD : a
DEC --> ADD : 即値
ADD --> REG : ADDI の結果
ADD --> AD : LBU・SW の番地
AD --> MEM : mem_addr
REG --> MEM : SW の値 (b)
MEM --> REG : LBU の 1 バイト
REG --> CMP : a・b
CMP --> NPC : 飛ぶか
PC --> NPC
NPC --> PC
PC --> MEM : mem_addr
@enduml
```

</details>

## 状態

| 状態 | バス | このクロックの終わりにすること |
| --- | --- | --- |
| `S_FETCH` (0) | `mem_valid` = 1、`mem_instr` = 1、番地は PC | `mem_ready` が来たら IR ← 読んだ語、`S_EXEC` へ |
| `S_EXEC` (1) | 何も出さない | ADDI: レジスタに書く。BEQ: 比べる。どちらも PC を進めて `S_FETCH` へ。LBU・SW: 番地を `addr` に入れて `S_MEM` へ。ほか: `S_TRAP` へ |
| `S_MEM` (2) | `mem_valid` = 1、番地は `addr`。SW なら `mem_wstrb` = 1111 | `mem_ready` が来たら、LBU は読んだバイトをレジスタに書く。PC を進めて `S_FETCH` へ |
| `S_TRAP` (3) | 何も出さない。`trap` = 1 | リセットまで止まる |

枠は valid の次のクロックに ready を返すので、`S_FETCH` と `S_MEM` は 2 クロックずつ。**ADDI と BEQ は 3 クロック、LBU と SW は 5 クロック**になる。
UART が送信中なら、`S_MEM` で ready が来るまで待つ。CPU の側に待つための回路は無く、「ready が来るまで状態を進めない」だけで済む。

## Verilog

`rv_cpu.v` (自作 4 命令版)。口の 10 本は 11-13 の PicoRV32 版と同じ。

```verilog
// rv_cpu.v (自作 4 命令版)  ADDI・LBU・SW・BEQ だけの RV32I (11-14)。枠 (rv_frame) の口は PicoRV32 版と同じ
// 1 命令は 取り出し (S_FETCH) → 実行 (S_EXEC) → メモリの読み書き (S_MEM、LBU と SW だけ) の順に進む
// ほかの命令に当たったら S_TRAP で止まり、trap を 1 にする
module rv_cpu (
    input  wire        clk,
    input  wire        resetn,     // 0 でリセット (PC = 0)
    output wire        mem_valid,
    output wire        mem_instr,
    input  wire        mem_ready,
    output wire [31:0] mem_addr,
    output wire [31:0] mem_wdata,
    output wire [3:0]  mem_wstrb,
    input  wire [31:0] mem_rdata,
    output wire        trap
);
    localparam [1:0] S_FETCH = 2'd0, S_EXEC = 2'd1, S_MEM = 2'd2, S_TRAP = 2'd3;

    reg [1:0]  state;
    reg [31:0] pc, ir, addr;
    reg [31:0] regs [0:31];        // x0〜x31。x0 は読むといつも 0 (書かない)

    // 命令を切り分ける。opcode は下の 7 ビット、funct3 は 14〜12 ビット
    wire [6:0] opcode = ir[6:0];
    wire [2:0] funct3 = ir[14:12];
    wire [4:0] rd     = ir[11:7];
    wire [4:0] rs1    = ir[19:15];
    wire [4:0] rs2    = ir[24:20];
    wire is_addi = (opcode == 7'b0010011) && (funct3 == 3'b000);
    wire is_lbu  = (opcode == 7'b0000011) && (funct3 == 3'b100);
    wire is_sw   = (opcode == 7'b0100011) && (funct3 == 3'b010);
    wire is_beq  = (opcode == 7'b1100011) && (funct3 == 3'b000);

    // 即値。どの形も、命令の最上位のビット (ir[31]) が符号
    wire [31:0] imm_i = {{20{ir[31]}}, ir[31:20]};                               // ADDI・LBU
    wire [31:0] imm_s = {{20{ir[31]}}, ir[31:25], ir[11:7]};                     // SW
    wire [31:0] imm_b = {{19{ir[31]}}, ir[31], ir[7], ir[30:25], ir[11:8], 1'b0}; // BEQ

    wire [31:0] a   = (rs1 == 5'd0) ? 32'd0 : regs[rs1];
    wire [31:0] b   = (rs2 == 5'd0) ? 32'd0 : regs[rs2];
    wire [31:0] sum = a + (is_sw ? imm_s : imm_i);       // ADDI の結果。LBU と SW では番地
    wire        take   = is_beq && (a == b);
    wire [31:0] pc_nxt = pc + (take ? imm_b : 32'd4);

    assign mem_valid = (state == S_FETCH) || (state == S_MEM);
    assign mem_instr = (state == S_FETCH);
    assign mem_addr  = (state == S_FETCH) ? pc : {addr[31:2], 2'b00};   // 読み書きは語の単位
    assign mem_wdata = b;
    assign mem_wstrb = (state == S_MEM && is_sw) ? 4'b1111 : 4'b0000;
    assign trap      = (state == S_TRAP);

    // LBU: 読んだ語から、番地の下 2 ビットで 1 バイトを選ぶ (下の番地が下の桁 = リトルエンディアン)
    wire [31:0] lbu_val = {24'd0, mem_rdata[{addr[1:0], 3'b000} +: 8]};

    // 終えた命令の記録 (試験台が PicoRV32 の rvfi_* と突き合わせる)
    /* verilator lint_off UNUSEDSIGNAL */
    reg        ret_valid;
    reg [31:0] ret_pc, ret_insn, ret_wdata;
    reg [4:0]  ret_rd;
    /* verilator lint_on UNUSEDSIGNAL */

    always @(posedge clk) begin
        ret_valid <= 1'b0;
        if (!resetn) begin
            state <= S_FETCH; pc <= 32'd0; ir <= 32'd0; addr <= 32'd0;
            ret_pc <= 32'd0; ret_insn <= 32'd0; ret_rd <= 5'd0; ret_wdata <= 32'd0;
        end else case (state)
            S_FETCH: if (mem_ready) begin ir <= mem_rdata; state <= S_EXEC; end
            S_EXEC: begin
                ret_pc <= pc; ret_insn <= ir; ret_rd <= 5'd0; ret_wdata <= 32'd0;
                if (is_addi) begin
                    if (rd != 5'd0) begin regs[rd] <= sum; ret_rd <= rd; ret_wdata <= sum; end
                    pc <= pc_nxt; state <= S_FETCH; ret_valid <= 1'b1;
                end else if (is_beq) begin
                    pc <= pc_nxt; state <= S_FETCH; ret_valid <= 1'b1;
                end else if (is_lbu || (is_sw && sum[1:0] == 2'b00)) begin
                    addr <= sum; state <= S_MEM;
                end else begin
                    state <= S_TRAP; ret_valid <= 1'b1;      // 知らない命令、語の境に無い SW
                end
            end
            S_MEM: if (mem_ready) begin
                if (is_lbu && rd != 5'd0) begin regs[rd] <= lbu_val; ret_rd <= rd; ret_wdata <= lbu_val; end
                pc <= pc_nxt; state <= S_FETCH; ret_valid <= 1'b1;
            end
            default: ;                                       // S_TRAP: リセットまで止まる
        endcase
    end
endmodule
```

- 切り分けは opcode と funct3 を比べるだけ。4 つのどれでもなければ `S_TRAP` へ行く
- 即値は、形ごとに命令のビットを並べ替えて符号を広げる。`imm_b` の並びが入り組んでいるのは、どの形でも符号を 31 ビットめ、レジスタの番号を同じ場所に置くための決まり
- `sum` は 1 つの足し算器で、ADDI では結果、LBU と SW では番地になる。`pc_nxt` がもう 1 つの足し算器
- x0 は、読む所で `rs1 == 0` なら 0 を出し、書く所で `rd != 0` を見る。メモリの 0 番めは使われない
- LBU は語を読み、番地の下 2 ビットで 8 ビットを選ぶ。上の 24 ビットは 0 (符号を広げない。広げるのは LB)
- `ret_*` は試験台が見る記録で、回路の外へは出ていない。合成すると消える

## プログラム

Hello (`hello.S`)。GNU のアセンブラ (11-13 の GCC に入っている) で機械語にする。

```text
# hello.S  ADDI・LBU・SW・BEQ の 4 命令だけで Hello を出す (11-14)
# 番地は x0 からの 12 ビットの即値 (-2048〜2047) だけで作る。文字列は 2047 番地より下、UART は -8 (0xFFFFFFF8)
    .text
    .globl _start
_start:
    addi  a5, zero, %lo(msg)    # a5 ← 文字列の番地
loop:
    lbu   a3, 0(a5)             # a3 ← 1 字
    beq   a3, zero, done        # 0 なら終わり
    sw    a3, -8(zero)          # UART に書く (送信が空くまで枠が待たせる)
    addi  a5, a5, 1
    beq   zero, zero, loop      # いつも飛ぶ (無条件のジャンプの代わり)
done:
    sw    zero, -4(zero)        # 止まる合図。exit_code = 0
halt:
    beq   zero, zero, halt
msg:
    .asciz "Hello, RISC-V!\n"
```

```bash
# WSL2 の bash
riscv-none-elf-gcc -march=rv32i -mabi=ilp32 -nostdlib -T link.ld -o hello.elf hello.S
riscv-none-elf-objdump -d -M no-aliases hello.elf
```

```text
   0:  02000793  addi  a5,zero,32
   4:  0007c683  lbu   a3,0(a5)
   8:  00068863  beq   a3,zero,18 <done>
   c:  fed02c23  sw    a3,-8(zero)
  10:  00178793  addi  a5,a5,1
  14:  fe0008e3  beq   zero,zero,4 <loop>
  18:  fe002e23  sw    zero,-4(zero)
  1c:  00000063  beq   zero,zero,1c <halt>
```

- 命令は 8 個 (32 バイト)、文字列を足して 48 バイト。11-13 の GCC の Hello (68 バイト) より小さい。スタックも `main` の呼び出しも無いため
- `-M no-aliases` は別名を使わずに出す指定。`li` や `beqz` と出ると、4 命令に収まっているかが見えにくい
- 11-13 の `link.ld` をそのまま使う (`.text` が 0 番地から)

命令を 1 つずつ試すプログラム (`sim/14-ops.S`、308 バイト) も書いた。負の即値、桁あふれ、x0 への書き込み、飛ばない BEQ、4 つのバイトの順、
LBU が符号を広げないこと、SW と LBU の読み戻し、後ろへ飛ぶ BEQ の 8 つを順に試し、通るたびに `A`〜`H` を UART に出す。違えば `!` を出して止まる。

## テストベンチ

試験台は 11-13 の `tb_rv.v` をそのまま使う。CPU のファイルを替えて読ませるだけで、枠も試験台も同じである。確かめは 3 段にした。

1. **Hello と命令の試し**: UART のピンから読み戻した字が `Hello, RISC-V!` と `ABCDEFGH` か
2. **PicoRV32 との突き合わせ**: 同じ `.hex` を PicoRV32 にも走らせ、`+trace=` の記録を `cmp` で比べる。
   命令の記録は 1 命令 1 行 (番地・機械語・書いたレジスタ・書いた値)、読み書きの記録はデータの読み書き 1 回 1 行 (番地・値)
3. **乱数のプログラム**: `sim/14-rv-rand.py` が 4 命令を乱数で 150 個並べた `.hex` を作る。200 本を両方の CPU で走らせて記録を比べる

乱数のプログラムは、初めに x1〜x31 を乱数で決め、データの所 (0x400〜0x7FF) を乱数で埋める。SW はデータの所へ語の境で書き、分岐は先の番地へだけ飛ぶので必ず終わる。
機械語は Python の中で組み立てるので、アセンブラの出力とは別の道で「命令の形」を確かめることにもなる。
時刻は比べない。PicoRV32 と自作ではクロックの数が違うが、**実行する命令の並びと、レジスタとメモリに書く値は同じはず**である。

## 動かす

```bash
# WSL2 の bash
cd 06-fpga/11-cpu/sim
PICORV32=<取ってきた所>/picorv32/picorv32.v sh 14-rv4-run.sh
```

本文の `rv_cpu.v` と `hello.S` は、sim の置き場では `14-rv4-cpu.v` `14-hello.S`。GCC が無ければ、置いてある `14-hello.hex` `14-ops.hex` を使う。

```text
hello.S: 48 バイト。命令の種類: addi 2  beq 3  lbu 1  sw 2
14-hello.hex と同じ
ops.S: 308 バイト。命令の種類: addi 29  beq 25  lbu 7  sw 13
14-ops.hex と同じ
lint rv_frame + rv_cpu (4 命令): 0 warnings
== 14-hello.hex (自作の 4 命令)
UART: "Hello, RISC-V!\n" (15 字、フレーミングの誤り 0)
命令 79 個: ADDI 16 LBU 16 SW 16 BEQ 31 BNE 0 LUI 0 JAL 0 JALR 0 ほか 0
最初のスタートビット: 17 クロックめ。UART を待ったのは 32522 クロック
halt: exit_code = 0、79 命令、32823 クロック (待ちを除くと 301)、trap = 0、bad_addr = 0
== 14-hello.hex (PicoRV32)
halt: exit_code = 0、79 命令、32846 クロック (待ちを除くと 464)、trap = 0、bad_addr = 0
Verilator と iverilog で同じ
PicoRV32 と、命令の記録 80 行・読み書きの記録 32 行が同じ
== 14-ops.hex (自作の 4 命令)
UART: "ABCDEFGH\n" (9 字、フレーミングの誤り 0)
命令 63 個: ADDI 29 LBU 7 SW 11 BEQ 16 BNE 0 LUI 0 JAL 0 JALR 0 ほか 0
最初のスタートビット: 18 クロックめ。UART を待ったのは 18533 クロック
halt: exit_code = 0、63 命令、18758 クロック (待ちを除くと 225)、trap = 0、bad_addr = 0
== 14-ops.hex (PicoRV32)
halt: exit_code = 0、63 命令、18773 クロック (待ちを除くと 349)、trap = 0、bad_addr = 0
Verilator と iverilog で同じ
PicoRV32 と、命令の記録 64 行・読み書きの記録 18 行が同じ
== 13-hello.hex (自作の 4 命令)
trap: 実行できない命令で止まった。1 命令、4 クロック、pc = 00000000
乱数のプログラム 200 本 (実行した命令は合わせて 32035 個) で、PicoRV32 と違ったのは 0 本
== yosys 0.33 synth_gowin rv_cpu (4 命令)
ALU 63  DFF 4  DFFR 10  DFFRE 95  LUT1 326  LUT2 95  LUT3 117  LUT4 116  MUX2_LUT5 157  MUX2_LUT6 69  MUX2_LUT7 24  MUX2_LUT8 11  RAM16SDP4 32
== Yosys 0.70+16 synth_gowin rv_cpu (4 命令)
ALU 63  DFF 4  DFFR 10  DFFRE 95  LUT1 100  LUT2 48  LUT3 67  LUT4 144  MUX2_LUT5 73  MUX2_LUT6 23  MUX2_LUT7 9  MUX2_LUT8 4  RAM16SDP4 32
PASS (全部)
```

11-13 の GCC の Hello (`13-hello.hex`) は、最初の命令の `lui` で止まる。**4 命令の CPU は、GCC の出力を動かせない**。これを 11-15 で直す。

## シミュレーションの波形

Hello の初めの 1 µs (マイクロ秒、27 クロック) を描いた。クロックの数え方と時刻は 11-13 と同じ (n クロックめが n × 37.037 ns)。PC は下の 5 ビットだけ出した。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/logic/14-rv4-four-instructions.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 命令は 3 か 5 クロック。sw の 2 クロック後に TXD が下がる
device: generic
time: 100ns/div
signals:
  CLK: clock 27MHz
  S1: edges 0ns=0 222.222ns=1 296.296ns=0 518.519ns=1 592.593ns=0 925.926ns=1
  S0: edges 0ns=0 74.074ns=1 111.111ns=0 185.185ns=1 222.222ns=0 370.37ns=1 407.407ns=0 481.481ns=1 518.519ns=0 666.667ns=1 703.704ns=0 777.778ns=1 814.815ns=0 888.889ns=1 925.926ns=0
  VALID: edges 0ns=1 74.074ns=0 111.111ns=1 185.185ns=0 222.222ns=1 370.37ns=0 407.407ns=1 481.481ns=0 518.519ns=1 666.667ns=0 703.704ns=1 777.778ns=0 814.815ns=1 888.889ns=0 925.926ns=1
  READY: edges 0ns=0 37.037ns=1 74.074ns=0 148.148ns=1 185.185ns=0 259.259ns=1 296.296ns=0 333.333ns=1 370.37ns=0 444.444ns=1 481.481ns=0 555.556ns=1 592.593ns=0 629.63ns=1 666.667ns=0 740.741ns=1 777.778ns=0 851.852ns=1 888.889ns=0 962.963ns=1
  INSTR: edges 0ns=1 74.074ns=0 111.111ns=1 185.185ns=0 296.296ns=1 370.37ns=0 407.407ns=1 481.481ns=0 592.593ns=1 666.667ns=0 703.704ns=1 777.778ns=0 814.815ns=1 888.889ns=0
  WR: edges 0ns=0 518.519ns=1 592.593ns=0
  PC4: edges 0ns=0 592.593ns=1 814.815ns=0
  PC3: edges 0ns=0 296.296ns=1 592.593ns=0
  PC2: edges 0ns=0 111.111ns=1 296.296ns=0 407.407ns=1 592.593ns=0 703.704ns=1
  PC1: low
  PC0: low
  TXD: edges 0ns=1 592.593ns=0
buses:
  STATE: S1 S0 dec
  PC: PC4..PC0 hex
cursors: [518.519ns, 592.593ns]
```

</details>

- 命令は `addi` (3 クロック)・`lbu` (5)・`beq` (3)・`sw` (5) と進む。STATE は 0 (取り出し) を 2 クロック、1 (実行) を 1 クロック。PC = 0x04 の `lbu` と 0x0C の `sw` では 2 (メモリ) が 2 クロック足される
- X1 (14 クロックめ) で `sw` が UART に書き始める (WR = 1)。15 クロックめに READY、X2 (16 クロックめ) で TXD が下がる。ΔX (Δ はデルタ) = 74.1 ns = 2 クロックは、11-13 の図2 と同じ。枠が同じだから同じになる
- PC = 0x14 の `beq zero, zero, loop` で PC が 0x04 に戻る。先読みをしないので、捨てる取り出しは無い
- PicoRV32 は最初の字まで 42 クロックだった (11-13)。こちらは 16 クロック。スタックの用意と `main` の呼び出しが無く、1 命令のクロックも少ない

## 見るべき値 (シミュレーションを実行して得た値)

| 項目 | 自作の 4 命令 | PicoRV32 | 分かること |
| --- | --- | --- | --- |
| UART に出た字 | `Hello, RISC-V!` と改行 | 同じ | 4 命令で Hello が出る |
| 実行した命令 | 79 個 (BEQ 31・ADDI 16・LBU 16・SW 16) | 同じ 79 個 | 1 字につき 5 命令。GCC の Hello (4 命令) より 1 つ多いのは、終わりの 0 を毎回調べるため |
| 命令の記録 | — | 80 行が一致 | 番地・機械語・書いたレジスタと値が 1 命令も違わない |
| 待ちを除いたクロック | 301 | 464 | 自作は PicoRV32 の 0.65 倍のクロックで同じ仕事をする |
| 1 命令のクロック | ADDI・BEQ が 3、LBU・SW が 5 | 4 と 7 (11-13) | 301 = 3 × 47 + 5 × 32 |
| 止まるまで | 32 823 クロック | 32 846 クロック | 差は 23 クロック (0.07 %)。ほとんどが UART の待ちなので、CPU を替えても変わらない |
| 乱数のプログラム | 200 本・32 035 命令 | 違ったのは 0 本 | 4 命令の範囲では PicoRV32 と同じに動く |
| GCC の Hello | `lui` で `trap` | 動く | 命令が足りない (11-15) |

突き合わせが効いているかは、わざと壊して確かめた。LBU が符号を広げるように 1 行を書き替えた CPU では、乱数の 200 本が 200 本とも PicoRV32 と違い、
命令の試しは `ABCDE!` で止まった (書き替えた版は置き場に残していない)。

## FPGA に載せるとき

`rv_cpu` だけを yosys の `synth_gowin` で合成した (枠の RAM は入れない)。PicoRV32 は既定のパラメータのまま。

| 回路 | Yosys 0.70+16 (OSS CAD Suite) | yosys 0.33 (`/usr/bin/yosys`) |
| --- | --- | --- |
| 自作の 4 命令 | LUT 359、MUX2 109、ALU 63、DFF 109、RAM16SDP4 32 | LUT 654、MUX2 261、ALU 63、DFF 109、RAM16SDP4 32 |
| PicoRV32 | LUT 1351、MUX2 285、ALU 352、DFF 573、RAM16SDP4 32 | LUT 1747、MUX2 406、ALU 424、DFF 573、RAM16SDP4 32 |

- ALU の 63 個は足し算器 2 つ (32 + 31。PC は 4 の倍数ずつ進む)。レジスタの 32 本は LUT の RAM (RAM16SDP4) になった
- 4 命令の CPU は、PicoRV32 の 4 分の 1 ほどの LUT で済む。命令が 4 つしか無く、シフトも比較の大小も割り込みも持たないため
- 実物の FPGA に載せて配置配線するのは 11-17 (PicoRV32)。この題の CPU は合成までで、配置配線はしていない

## シミュレーションでの確かめ

xPack GNU RISC-V Embedded GCC 15.2.0・Python 3.12・Verilator 5.042・iverilog 12・yosys 0.33・Yosys 0.70+16 で `sim/14-rv4-run.sh` を走らせた。
PicoRV32 は YosysHQ/picorv32 の `ef203c2`。置き場は `sim/14-rv4-cpu.v` `sim/14-hello.S` `sim/14-ops.S` `sim/14-hello.hex` `sim/14-ops.hex` `sim/14-rv-rand.py`
(枠と試験台は `sim/13-rv-frame.v` `sim/13-rv-tb.v`)。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 機械語 | Hello 48 バイト、試し 308 バイト。4 種類だけ | 同じ。作り直した `.hex` は置いてある物と一致 | 合った |
| 手で組んだ 2 語 | 0xFED02C23・0x00068863 | `objdump` の 0x0C・0x08 番地と同じ | 合った |
| lint (`-Wall`、枠と CPU) | 警告 0 件 | 0 件 | 合った |
| Hello | 15 字、79 命令、32 823 クロック、待ちを除くと 301 | 同じ (Verilator・iverilog) | 合った |
| 命令の試し | `ABCDEFGH` と改行、63 命令 | 同じ | 合った |
| PicoRV32 との突き合わせ | 記録が一致 | Hello 80 行と 32 行、試し 64 行と 18 行が一致 | 合った |
| 乱数のプログラム | 200 本とも一致 | 違ったのは 0 本 (32 035 命令) | 合った |
| わざと壊した版 | 見つかる | 200 本とも違う。試しは `ABCDE!` で exit_code = 1 | 合った |
| GCC の Hello | `trap` | 1 命令めで `trap` | 合った |
| 図2 | 表の時刻と値 | VCD をクロックごとの表にして読んだ値 | 合った |
| 合成 | 上の表 | 「動かす」の出力のとおり (LUT と MUX2 は種類ごとの数を足した) | 合った |

配置配線と実機での確かめはしていない (SIM の題)。

## 出典

- 自作。命令の形 (opcode・funct3・即値の並び) と x0 の決まりは [The RISC-V Instruction Set Manual](https://github.com/riscv/riscv-isa-manual) Volume I の RV32I の章
- 突き合わせの相手は [PicoRV32](https://github.com/YosysHQ/picorv32) (YosysHQ、ISC ライセンス)。終えた命令の記録は `RISCV_FORMAL` で出る `rvfi_*` (11-13)
- 取り出し・実行・メモリの順に状態機械で進める作りは 11-11 と同じ

参考: [RISC-V (Wikipedia)](https://ja.wikipedia.org/wiki/RISC-V)
