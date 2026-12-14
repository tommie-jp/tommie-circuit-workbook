---
book: fpga
chapter: 11
id: 11-13
title: C を RV32I の機械語にして PicoRV32 で Hello を出す — CPU を差し替えられる枠を作る
tier: 300
source: 自作 (CPU は YosysHQ の PicoRV32、ISC ライセンス。picorv32.v はこのリポジトリに置かず、公開のリポジトリから取ってくる。uart_tx は 7-1 の物)
board: —
device: SIM
---

# 11-13 C を RV32I の機械語にして PicoRV32 で Hello を出す — CPU を差し替えられる枠を作る

この題は PC の Verilator と iverilog だけで動かす。組まない題なので、実体配線図と Analog Discovery 3 は入れない。
オシロの代わりに、シミュレーションの波形をロジックアナライザの画面の形に描く。

11-11 までの CPU は、命令セットを自分で決めた。だからプログラムも自分のアセンブラ (11-6) で書くしかなかった。
この題からは **RISC-V** の RV32I を使う。RV32I は仕様が公開されている 32 ビットの命令セットで、GCC が機械語を出せる。
C で書いた Hello を GCC で機械語にし、既製の CPU の [PicoRV32](https://github.com/YosysHQ/picorv32) に走らせて、UART のピンから字を読み戻す。

もう 1 つの狙いは **枠** である。RAM と UART を CPU から切り離し、CPU を差す口 (バス) を決めておく。
11-14 と 11-15 では、この枠の同じ口に自作の CPU を差し、同じ機械語を走らせて PicoRV32 と突き合わせる。
第 13 章の Linux は RV64GC の大きなコア (mmRISC-2) を既製のまま回した。ここは逆に、Hello に要る最小の所から組み上げる。

## 決めたこと

| 項目 | 決め | 理由 |
| --- | --- | --- |
| 命令セット | RV32I (`-march=rv32i -mabi=ilp32`) | 整数の基本の命令だけ。掛け算も圧縮命令も使わない |
| RAM | 0 番地から 4 KB (1024 語)。命令もデータもスタックもここ | リセットで PicoRV32 が 0 番地から取り出す。FPGA のブロック RAM と同じ「次のクロックに読める」形にする (11-17) |
| I/O の番地 | 0xFFFF_FFF4 出力ピン、0xFFFF_FFF8 UART の送信、0xFFFF_FFFC 止まる合図 | 番地空間の一番上。`sw a3,-8(zero)` のように **x0 からの 12 ビットの即値で届く**。11-14 の 4 命令の CPU は上位の番地を作る LUI を持たない |
| バス | `mem_valid`・`mem_instr`・`mem_ready`・`mem_addr`・`mem_wdata`・`mem_wstrb`・`mem_rdata` | PicoRV32 の口の名前と意味をそのまま使う。CPU が valid を 1 にして待ち、枠が ready を返す |
| UART | 115 200 bps、8N1。送っている間に次の字を書かれたら、**ready を返さず CPU を待たせる** | プログラムに「送信が空くまで待つ」処理が要らない。4 命令の CPU でも Hello が書ける |
| 止め方 | 0xFFFF_FFFC に書くと `halt` が 1 | 試験台が終わりを知る。`main` の戻り値を書く |
| クロック | 27 MHz | Tang Nano 20K・9K の水晶と同じ (11-17)。1 ビットは 234 クロック |
| CPU の差し方 | 枠は `rv_cpu` という名前のモジュールを置く。どのファイルの `rv_cpu` を一緒に読ませるかで CPU が替わる | 枠のファイルを 1 字も替えずに CPU を替えられる |

出力ピンの番地は 11-16 から使う。この題では書かない。

## ブロック図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/plantuml/13-riscv-hello-picorv32.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 枠 (rv_frame) は番地で 4 つに分ける。CPU は rv_cpu の口に差す

rectangle "rv_cpu\n(PicoRV32 を差す)" as CPU #E6F4EA
rectangle "rv_frame" as F {
  rectangle "番地を分ける\nis_ram・is_pin\nis_uart・is_halt" as DEC #FFF8E1
  rectangle "RAM 4 KB\n0x0000_0000〜\n(hello.hex)" as RAM #FFF8E1
  rectangle "出力ピン\n0xFFFF_FFF4" as PIN #FFF8E1
  rectangle "uart_tx (7-1)\n0xFFFF_FFF8" as U #FFF8E1
  rectangle "止まる合図\n0xFFFF_FFFC" as H #FFF8E1
  rectangle "ready を返す\n(UART は空くまで待たせる)" as RDY #E8F0FE
}
rectangle "試験台\n(TXD から字を読み戻す)" as TB

CPU --> DEC : valid・addr\nwdata・wstrb
DEC --> RAM
DEC --> PIN
DEC --> U
DEC --> H
RAM --> CPU : rdata
RDY --> CPU : ready
U --> RDY : busy
U --> TB : TXD
H --> TB : halt
@enduml
```

</details>

## C を機械語にする

道具は RISC-V 用の GCC。この題では [xPack GNU RISC-V Embedded GCC](https://github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack) の 15.2.0 (`riscv-none-elf-gcc`) を使った。
OS もライブラリも無い所で動かすので、ソースは 3 つ要る。リセットの直後に動く `start.S`、置き場を決める `link.ld`、本体の `hello.c` である。

`start.S`:

```text
# start.S  リセットで最初に動く所 (11-13)。スタックの底を決めて main を呼び、戻り値を止まる合図に書く
    .section .text.start
    .globl _start
_start:
    lui   sp, %hi(_stack_top)
    addi  sp, sp, %lo(_stack_top)
    jal   ra, main
    sw    a0, -4(zero)          # 0xFFFFFFFC: 止まる合図
1:  jal   zero, 1b              # ここで回り続ける
```

`link.ld`:

```text
/* link.ld  枠の RAM (0 番地から 4 KB) に全部を置く (11-13) */
MEMORY { RAM (rwx) : ORIGIN = 0x00000000, LENGTH = 4096 }
SECTIONS {
  .text   : { *(.text.start) *(.text*) } > RAM
  .rodata : { *(.rodata*) *(.srodata*) } > RAM
  .data   : { *(.data*) *(.sdata*) } > RAM
  .bss    : { *(.bss*) *(.sbss*) *(COMMON) } > RAM
  _stack_top = ORIGIN(RAM) + LENGTH(RAM);
}
```

`hello.c`:

```c
/* hello.c  UART の番地に 1 字ずつ書く (11-13)。枠が前の字を送り終えるまで CPU を待たせるので、待つ処理は書かない */
#define UART_TX (*(volatile unsigned int *)0xFFFFFFF8u)

static void put(const char *s)
{
    while (*s)
        UART_TX = *s++;
}

int main(void)
{
    put("Hello, RISC-V!\n");
    return 0;
}
```

- `.text.start` を先頭に置くので、`_start` が 0 番地に来る。C の `main` は、スタックポインタ `sp` が決まっていないと呼べない
- `volatile` は「この番地への書き込みを省くな」の印。無いと、GCC は同じ番地への 15 回の書き込みを最後の 1 回にまとめてよい
- `-ffreestanding -nostdlib` で、標準ライブラリも既定の起動の処理もつながない

```bash
# WSL2 の bash
riscv-none-elf-gcc -march=rv32i -mabi=ilp32 -Os -ffreestanding -nostdlib -Wall \
  -T link.ld -o hello.elf start.S hello.c
riscv-none-elf-objcopy -O binary hello.elf hello.bin
od -An -tx4 -v -w4 hello.bin | tr -d ' ' > hello.hex      # 1 行に 1 語 ($readmemh の形)
riscv-none-elf-objdump -d hello.elf
```

`objdump` の出力 (逆アセンブル)。左から番地、機械語、命令である。

```text
00000000 <_start>:
   0:  00001137  lui   sp,0x1
   4:  00010113  mv    sp,sp
   8:  00c000ef  jal   14 <main>
   c:  fea02e23  sw    a0,-4(zero) # fffffffc
  10:  0000006f  j     10 <_start+0x10>

00000014 <main>:
  14:  03400793  li    a5,52
  18:  04300713  li    a4,67
  1c:  0007c683  lbu   a3,0(a5)
  20:  00178793  addi  a5,a5,1
  24:  fed02c23  sw    a3,-8(zero) # fffffff8
  28:  fee79ae3  bne   a5,a4,1c <main+0x8>
  2c:  00000513  li    a0,0
  30:  00008067  ret
```

- 全部で 68 バイト (17 語)。命令が 13 個、その後ろの 0x34 番地から文字列の 16 バイト
- `put` は `main` の中に埋め込まれた。GCC は文字列の長さを知っているので、終わりの 0 を探さず、番地が 67 (0x43) に届くまで回す形に書き換えた
- `mv` `li` `j` `ret` は別名で、機械語は `addi`・`addi`・`jal`・`jalr` である。数えると **ADDI 5・SW 2・JAL 2・LUI・LBU・BNE・JALR が 1 つずつの 7 種類**しかない
- UART への書き込みは `sw a3,-8(zero)` の 1 命令。0xFFFF_FFF8 は −8 なので、いつも 0 のレジスタ `zero` (x0) からの即値で届く

最適化しない (`-O0`) と 168 バイトになり、変数をスタックに置くので `lw` (6 個) が加わって 8 種類になる。
11-15 で自作の CPU に載せるのは、上の `-Os` の 7 種類のほうである。

## Verilog

`rv_frame.v` が枠、`rv_cpu.v` が CPU の差し口である。`uart_tx` は 7-1 の物をそのまま使う。

`rv_frame.v`:

```verilog
// rv_frame.v  RV32I の CPU を差す枠 (11-13)。番地で RAM・出力ピン・UART の送信・止まる合図に分ける
//   0x0000_0000〜  RAM (MEM_WORDS 語。プログラムもデータもスタックもここ)
//   0xFFFF_FFF4    出力ピン 8 本。1 を書いたビットが反転する (11-16 から使う)
//   0xFFFF_FFF8    UART の送信。書いた下 8 ビットを 1 字送る。前の字を送っている間は ready を返さず、CPU を待たせる
//   0xFFFF_FFFC    止まる合図。書くと halt = 1、書いた下 8 ビットが exit_code
// CPU は rv_cpu という名前のモジュール。どのファイルの rv_cpu を一緒に読ませるかで CPU が替わる
// バスの約束: CPU が mem_valid を 1 にして待つ。枠が mem_ready を 1 クロックだけ 1 にしたら、その読み書きは終わり
module rv_frame #(
    parameter integer MEM_WORDS = 1024,          // 4 KB
    /* verilator lint_off UNUSEDPARAM */         // RV_RAM_INIT のときは HEX を使わない
    parameter         HEX       = "hello.hex",   // RAM の初めの中身 (1 行に 1 語、16 進 8 桁)
    /* verilator lint_on UNUSEDPARAM */
    parameter integer CLK_HZ    = 27_000_000,
    parameter integer BAUD      = 115_200
) (
    input  wire       clk,
    input  wire       rst,        // 同期リセット (1 でリセット)
    output wire       txd,
    output reg  [7:0] pin,
    output reg        halt,
    output reg  [7:0] exit_code,
    output wire       trap,       // CPU が実行できない命令に当たって止まった
    output reg        bad_addr    // 何も無い番地を読み書きした
);
    localparam integer AW = $clog2(MEM_WORDS);

    /* verilator lint_off UNUSEDSIGNAL */        // mem_instr と番地の下 2 ビットは、枠では使わない
    wire        mem_valid, mem_instr;
    wire [31:0] mem_addr;
    /* verilator lint_on UNUSEDSIGNAL */
    reg         mem_ready;
    wire [31:0] mem_wdata;
    wire [3:0]  mem_wstrb;
    wire [31:0] mem_rdata;

    rv_cpu cpu (.clk(clk), .resetn(!rst), .mem_valid(mem_valid), .mem_instr(mem_instr),
                .mem_ready(mem_ready), .mem_addr(mem_addr), .mem_wdata(mem_wdata),
                .mem_wstrb(mem_wstrb), .mem_rdata(mem_rdata), .trap(trap));

    // 番地を分ける
    wire is_ram  = (mem_addr[31:AW+2] == {(30-AW){1'b0}});
    wire is_io   = (mem_addr[31:4] == 28'hFFFF_FFF);
    wire is_pin  = is_io && (mem_addr[3:2] == 2'b01);
    wire is_uart = is_io && (mem_addr[3:2] == 2'b10);
    wire is_halt = is_io && (mem_addr[3:2] == 2'b11);
    wire req     = mem_valid && !mem_ready;      // 新しい読み書きが来ている
    wire wr      = (mem_wstrb != 4'b0000);

    // RAM: 番地を入れた次のクロックに読んだ値が出る (FPGA のブロック RAM と同じ形)。書きはバイトごと
    reg [31:0] ram [0:MEM_WORDS-1];
    reg [31:0] ram_q;
    wire [AW-1:0] widx = mem_addr[AW+1:2];
`ifdef RV_RAM_INIT
    // ファイルの無い所 (Pico 2 の Soft-FPGA) では、中身を initial の代入の並びで持つ (5-26。11-16 で使う)
    initial begin
`include "ram_init.vh"
    end
`else
`ifndef SYNTHESIS
    reg [8*256-1:0] fname;
`endif
    initial begin
`ifndef SYNTHESIS
        if ($value$plusargs("hex=%s", fname)) $readmemh(fname, ram);
        else
`endif
        $readmemh(HEX, ram);
    end
`endif
    always @(posedge clk)
        if (req && is_ram) begin
            ram_q <= ram[widx];
            if (mem_wstrb[0]) ram[widx][7:0]   <= mem_wdata[7:0];
            if (mem_wstrb[1]) ram[widx][15:8]  <= mem_wdata[15:8];
            if (mem_wstrb[2]) ram[widx][23:16] <= mem_wdata[23:16];
            if (mem_wstrb[3]) ram[widx][31:24] <= mem_wdata[31:24];
        end

    // UART の送信 (7-1 の uart_tx)
    reg        tx_start;
    reg  [7:0] tx_data;
    wire       tx_busy;
    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(tx_data), .start(tx_start), .txd(txd), .busy(tx_busy));

    // ready を返す。RAM と止まる合図と出力ピンは次のクロック、UART の書きは送信が空くまで待たせる
    reg sel_ram;
    always @(posedge clk) begin
        mem_ready <= 1'b0;
        tx_start  <= 1'b0;
        if (rst) begin
            pin <= 8'd0; halt <= 1'b0; exit_code <= 8'd0; bad_addr <= 1'b0;
            sel_ram <= 1'b0; tx_data <= 8'd0;
        end else if (req) begin
            sel_ram <= is_ram;
            if (is_uart && wr) begin
                if (!tx_busy) begin
                    tx_data   <= mem_wdata[7:0];
                    tx_start  <= 1'b1;
                    mem_ready <= 1'b1;
                end
            end else begin
                mem_ready <= 1'b1;
                if (is_pin  && wr) pin <= pin ^ mem_wdata[7:0];
                if (is_halt && wr) begin halt <= 1'b1; exit_code <= mem_wdata[7:0]; end
                if (!is_ram && !is_io) bad_addr <= 1'b1;
            end
        end
    end

    // 読んだ値: RAM はそのまま。I/O は UART の番地だけ「送っている間 1」、ほかは 0
    reg [31:0] io_q;
    always @(posedge clk)
        if (req) io_q <= is_uart ? {31'd0, tx_busy} : (is_pin ? {24'd0, pin} : 32'd0);
    assign mem_rdata = sel_ram ? ram_q : io_q;
endmodule
```

`rv_cpu.v` (PicoRV32 版):

```verilog
// rv_cpu.v (PicoRV32 版)  枠 (rv_frame) の CPU の口に PicoRV32 を差す (11-13)
// PicoRV32 のパラメータは既定のまま。使わない口 (先読み・コプロセッサ・割り込み・トレース) は閉じる
module rv_cpu (
    input  wire        clk,
    input  wire        resetn,     // 0 でリセット
    output wire        mem_valid,  // 読み書きをしたい
    output wire        mem_instr,  // その読みは命令の取り出し
    input  wire        mem_ready,  // 枠が応えた
    output wire [31:0] mem_addr,
    output wire [31:0] mem_wdata,
    output wire [3:0]  mem_wstrb,  // 書くバイト (0000 なら読み)
    input  wire [31:0] mem_rdata,
    output wire        trap
);
    /* verilator lint_off PINCONNECTEMPTY */
    picorv32 u (
        .clk(clk), .resetn(resetn), .trap(trap),
        .mem_valid(mem_valid), .mem_instr(mem_instr), .mem_ready(mem_ready),
        .mem_addr(mem_addr), .mem_wdata(mem_wdata), .mem_wstrb(mem_wstrb), .mem_rdata(mem_rdata),
        .mem_la_read(), .mem_la_write(), .mem_la_addr(), .mem_la_wdata(), .mem_la_wstrb(),
        .pcpi_valid(), .pcpi_insn(), .pcpi_rs1(), .pcpi_rs2(),
        .pcpi_wr(1'b0), .pcpi_rd(32'd0), .pcpi_wait(1'b0), .pcpi_ready(1'b0),
        .irq(32'd0), .eoi(), .trace_valid(), .trace_data());
    /* verilator lint_on PINCONNECTEMPTY */
endmodule
```

- `req` は「valid が来ていて、まだ ready を返していない」。ready を返した次のクロックは、CPU がまだ valid を下げていないので、同じ読み書きを 2 度受けないために除く
- RAM は `req` のクロックで番地を取り込み、次のクロックに `ram_q` に出す。そのクロックに `mem_ready` も 1 になる。どの読み書きも **2 クロック** かかる
- UART の書きは、`tx_busy` が 0 のときだけ `tx_start` と `mem_ready` を出す。1 のあいだは何もしないので、CPU は valid を出したまま待つ。**待たせるのに要る回路は `if (!tx_busy)` の 1 行**である
- 番地の上の 28 ビットが全部 1 なら I/O。RAM でも I/O でもない番地は `bad_addr` を立てて ready を返す (CPU を止めない)
- `RV_RAM_INIT` を定義すると、RAM の中身を `$readmemh` でなく `initial` の代入の並び (`ram_init.vh`) で持つ。ファイルの無い Pico 2 で使う (11-16)。この題では定義しない
- `rv_cpu` の 10 本の口が、この章の残りで自作の CPU が合わせる約束になる

## テストベンチ

試験台 (`tb_rv.v`) は枠を 27 MHz・115 200 bps のまま回し、**TXD のピンから字を読み戻す**。字を読む所だけ示す (全文は `sim/13-rv-tb.v`)。

```verilog
    // TXD を読み戻す。立ち下がりから 1.5 ビット後に最初のビット、あとは 1 ビットごと
    reg  [7:0] text [0:255];
    integer    nchar, phase, nb, first_start, nfe;
    reg        rx_busy, txd_d;
    reg  [7:0] sh;
    always @(posedge clk) if (!rst) begin
        clocks = clocks + 1;                     // リセットを解いてからのクロック数
        if ((halt || trap) && endclk < 0) endclk = clocks;   // 止まったクロック
        if (!rx_busy) begin
            if (txd_d && !txd) begin
                rx_busy = 1; nb = 0; phase = DIV + DIV / 2 - 1;
                if (first_start < 0) first_start = clocks;
            end
        end else if (phase != 0) phase = phase - 1;
        else if (nb < 8) begin sh[nb] = txd; nb = nb + 1; phase = DIV - 1; end
        else begin
            if (!txd) nfe = nfe + 1;             // ストップビットが 0 ならフレーミングの誤り
            if (nchar < 256) begin text[nchar] = sh; nchar = nchar + 1; end
            rx_busy = 0;
        end
        txd_d = txd;
    end
```

- 枠の中の `tx_data` を覗かず、ピンの波形から字を組み立てる。ボーレートの分周やビットの順を間違えていれば、ここで字が化ける
- 終えた命令は、PicoRV32 を `RISCV_FORMAL` を定義して読ませると出る `rvfi_valid`・`rvfi_pc_rdata`・`rvfi_insn`・`rvfi_rd_addr`・`rvfi_rd_wdata` で数える。
  `+trace=` を付けると、1 命令 1 行 (番地・機械語・書いたレジスタ・書いた値) の記録をファイルに残す。11-14 と 11-15 で自作の CPU の記録と比べる
- バスの取り出しの回数は命令の数にならない。PicoRV32 は次の命令を先に読み、分岐が飛ぶとそれを捨てる (図2)

## 動かす

```bash
# WSL2 の bash
git clone https://github.com/YosysHQ/picorv32
cd 06-fpga/11-cpu/sim
PICORV32=<取ってきた所>/picorv32/picorv32.v sh 13-rv-run.sh
```

`13-rv-run.sh` は、GCC での機械語づくり、lint、Verilator と iverilog での実行を回す。GCC が無ければ、置いてある `13-hello.hex` を使う。
本文の `rv_frame.v` `rv_cpu.v` `tb_rv.v` と `start.S` `link.ld` `hello.c` は、sim の置き場では `13-` を頭に付けた名前で置いた。

```text
riscv-none-elf-gcc (xPack GNU RISC-V Embedded GCC x86_64) 15.2.0: hello.bin 68 バイト、17 語
命令の種類: addi 5  bne 1  jal 2  jalr 1  lbu 1  lui 1  sw 2
13-hello.hex と同じ
lint: 警告 43 件のうち、枠と差し口のファイルは 0 件
UART: "Hello, RISC-V!\n" (15 字、フレーミングの誤り 0)
命令 68 個: ADDI 19 LBU 15 SW 16 BEQ 0 BNE 15 LUI 1 JAL 1 JALR 1 ほか 0
最初のスタートビット: 43 クロックめ。UART を待ったのは 32438 クロック
halt: exit_code = 0、68 命令、32852 クロック (待ちを除くと 414)、trap = 0、bad_addr = 0
Verilator と iverilog で、出力も命令の記録 (69 行) も同じ
-O0: 168 バイト。命令の種類: addi 14  bne 1  jal 4  jalr 2  lbu 2  lui 1  lw 6  sw 8
-O0: 命令 166 個: ADDI 42 LBU 31 SW 36 BEQ 0 BNE 16 LUI 1 JAL 3 JALR 2 ほか 35 halt: exit_code = 0、166 命令、33015 クロック (待ちを除くと 1025)、trap = 0、bad_addr = 0
PASS
```

lint の 43 件は全部 `picorv32.v` の中の警告 (ブロッキング代入 21・名前の無い generate 7・使わない信号 15) で、手を入れない。

## シミュレーションの波形

クロックは、リセットを解いた後の立ち上がりを 1 から数える。n クロックめの時刻は n × 37.037 ns (27 MHz)。
1 字めの `H` を UART に書く所を、1.2 µs (マイクロ秒) から 1 µs ぶん描いた。番地は下の 8 ビットだけ出した。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/logic/13-riscv-hello-picorv32-1.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 SW が 0xFFFFFFF8 に H を書き、2 クロック後に TXD のスタートビットが始まる
device: generic
time: 100ns/div
start: 1200ns
signals:
  CLK: clock 27MHz
  VALID: edges 1200ns=0 1222.222ns=1 1296.296ns=0 1370.37ns=1 1444.444ns=0 1481.481ns=1 1555.556ns=0 1629.63ns=1 1703.704ns=0 1740.741ns=1 1814.815ns=0 1888.889ns=1 1962.963ns=0 2000ns=1 2074.074ns=0 2148.148ns=1
  READY: edges 1200ns=0 1259.259ns=1 1296.296ns=0 1407.407ns=1 1444.444ns=0 1518.519ns=1 1555.556ns=0 1666.667ns=1 1703.704ns=0 1777.778ns=1 1814.815ns=0 1925.926ns=1 1962.963ns=0 2037.037ns=1 2074.074ns=0 2185.185ns=1
  INSTR: edges 1200ns=0 1222.222ns=1 1481.481ns=0 1629.63ns=1 2000ns=0 2148.148ns=1
  WR: edges 1200ns=0 1481.481ns=1 1629.63ns=0
  A7: edges 1200ns=0 1481.481ns=1 1629.63ns=0
  A6: edges 1200ns=0 1481.481ns=1 1629.63ns=0
  A5: edges 1200ns=1 1740.741ns=0 1888.889ns=1
  A4: edges 1200ns=1 1222.222ns=0 1481.481ns=1 1629.63ns=0 1740.741ns=1 1888.889ns=0 2000ns=1 2148.148ns=0
  A3: edges 1200ns=0 1370.37ns=1 1888.889ns=0
  A2: edges 1200ns=1 1370.37ns=0 1629.63ns=1 1888.889ns=0 2000ns=1
  A1: low
  A0: low
  TXD: edges 1200ns=1 1555.556ns=0
buses:
  ADDR: A7..A0 hex
cursors: [1481.481ns, 1555.556ns]
```

</details>

- 取り出し (INSTR = 1) は 0x24 (`sw`)・0x28 (`bne`) と進む。どれも VALID の次のクロックに READY が返る
- X1 (40 クロックめ) で `sw` が番地 0xF8 (0xFFFF_FFF8 の下 8 ビット) に書き始める。WR = 1、INSTR = 0。41 クロックめに READY、X2 (42 クロックめ) で TXD が下がる。ΔX (Δ はデルタ) = 74.1 ns = 2 クロック
- その後の 0x2C の取り出しは**先読み**である。`bne` が飛ぶと決まると捨てて、0x1C (`lbu`) を取り出し直す。番地 0x34 の読み (INSTR = 0) が文字列の 1 語めで、2 字めの `e` を取り出す

2 字めから先は、前の字を送り終えるまで待つ。100 µs ぶんを描いた。`WAIT` は「UART への書きが来ていて、送信が空かない」間 1 にした印で、VCD の 4 本の信号の AND で作った。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/logic/13-riscv-hello-picorv32-2.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図3 2 字めの SW は、H を送り終えるまで 2317 クロック待つ
device: generic
time: 10us/div
signals:
  TXD: edges 0us=1 1.556us=0 36.222us=1 44.889us=0 62.222us=1 70.889us=0 79.556us=1 88.296us=0 96.963us=1
  WAIT: edges 0us=0 2.407us=1 88.222us=0 89.148us=1
decode:
  UART: uart TXD baud 115385 8N1 ascii
cursors: [1.556us, 88.296us]
```

</details>

- X1 は `H` (0x48)、X2 は `e` (0x65) のスタートビット。ΔX = 86.74 µs = 2342 クロックが 1 字の間隔。字そのものは 10 ビット × 234 = 2340 クロックで、ready を返して次の字を始めるまでに 2 クロック足される
- `WAIT` が 1 の 2.407〜88.222 µs (65〜2382 クロックめ) は、CPU が valid を出したまま止まっている。プログラムは 1 命令も進まない。切れ目の 0.93 µs (25 クロック) で次の字を取り出し、また待つ
- 送る速さは 27 MHz ÷ 234 = 115 385 bps (115 200 bps から +0.16 %)

## 見るべき値 (シミュレーションを実行して得た値)

| 項目 | 値 | 分かること |
| --- | --- | --- |
| UART に出た字 | `Hello, RISC-V!` と改行の 15 字。フレーミングの誤り 0 | GCC の機械語が PicoRV32 で動いた |
| 機械語の大きさ | 68 バイト (命令 13 個 + 文字列 16 バイト) | `-Os`。`-O0` は 168 バイト |
| 機械語の命令の種類 | 7 種類 (LUI・ADDI・LBU・SW・BNE・JAL・JALR) | 11-15 の自作の CPU が持てばよい命令 |
| 実行した命令 | 68 個 (ADDI 19・SW 16・LBU 15・BNE 15・LUI 1・JAL 1・JALR 1) | 1 字につき `lbu`・`addi`・`sw`・`bne` の 4 命令 |
| 止まるまで | 32 852 クロック = 1.217 ms | そのうち 32 438 クロックは UART の待ち |
| 待ちを除いたクロック | 414 クロックで 68 命令 = 1 命令あたり 6.1 クロック | PicoRV32 は 1 命令に何クロックも使う作り |
| 命令ごとのクロック (この枠で) | LUI・ADDI・JAL・飛ばない BNE が 4、LBU・SW・JALR・飛ぶ BNE が 7 | 取り出しに 4、メモリの読み書きか取り出し直しに 3 |
| 1 字の間隔 | 2342 クロック = 86.74 µs (図3 の ΔX) | 待ちが 2317、進むのが 25 クロック (4 命令) |
| 最初のスタートビット | 42 クロックめ = 1.556 µs (図2 の X2) | 試験台は次のクロックで気づくので 43 と出す |

1 字 86.74 µs のうち CPU が働くのは 25 クロック (0.93 µs) で、残りの 99 % は UART を待っている。
速い CPU に替えても Hello の出る時間は変わらない。CPU の速さを比べるには、待ちを除いたクロックを見る (11-15)。

## シミュレーションでの確かめ

xPack GNU RISC-V Embedded GCC 15.2.0・Verilator 5.042・iverilog 12 で `sim/13-rv-run.sh` を走らせた。
PicoRV32 は YosysHQ/picorv32 の `ef203c2` (2026-09-07) の `picorv32.v`。
置き場は `sim/13-rv-frame.v` `sim/13-rv-cpu-picorv32.v` `sim/13-rv-tb.v` `sim/13-start.S` `sim/13-link.ld` `sim/13-hello.c` `sim/13-hello.hex`
(`uart_tx` は `sim/12-apple1-fpga-uart-tx.v`)。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 機械語 | 68 バイト・17 語・7 種類 | 同じ。作り直した `.hex` は置いてある `13-hello.hex` と一致 | 合った |
| lint (`-Wall`、枠と差し口と `uart_tx`) | 警告 0 件 | 0 件 (`picorv32.v` の中は 43 件) | 合った |
| UART の字 | `Hello, RISC-V!\n` の 15 字 | 同じ (TXD のピンから読み戻した) | 合った |
| 命令の数と内訳 | 68 個 | 同じ (Verilator・iverilog) | 合った |
| クロック | 32 852、待ち 32 438、残り 414 | 同じ | 合った |
| 2 つのシミュレータ | 出力も命令の記録も同じ | 記録 69 行 (68 命令と終わりの 1 行) が一致 | 合った |
| `-O0` | 168 バイト・8 種類・166 命令 | 同じ。`Hello` は同じく出て `halt` | 合った |
| 図2・図3 | 表の時刻 | VCD をクロックごとの表にして読んだ値 | 合った |
| 命令ごとのクロック | 4 と 7 | VCD の `rvfi_valid` の間隔 (待ちの無い所) | 合った |

合成・配置配線と実機での確かめはしていない (SIM の題)。FPGA に載せるのは 11-17。

## 出典

- 自作 (枠・差し口・試験台・Hello)。CPU は [PicoRV32](https://github.com/YosysHQ/picorv32) (YosysHQ、Claire Xenia Wolf、ISC ライセンス)。
  `mem_valid`・`mem_ready` などのバスの名前と意味、`RISCV_FORMAL` で出る `rvfi_*` の口は PicoRV32 の README と `picorv32.v` による
- 命令の形と別名 (`li` `mv` `j` `ret`): [The RISC-V Instruction Set Manual](https://github.com/riscv/riscv-isa-manual) Volume I の RV32I の章
- コンパイラ: [xPack GNU RISC-V Embedded GCC](https://github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack)。`-march` `-mabi` は [GCC の RISC-V Options](https://gcc.gnu.org/onlinedocs/gcc/RISC-V-Options.html)、
  リンカスクリプトは [GNU ld の Scripts](https://sourceware.org/binutils/docs/ld/Scripts.html)
- `uart_tx` は 7-1

参考: [RISC-V (Wikipedia)](https://ja.wikipedia.org/wiki/RISC-V)
