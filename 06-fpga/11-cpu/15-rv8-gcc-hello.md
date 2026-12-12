---
book: fpga
chapter: 11
id: 11-15
title: 自作の RV32I を 8 命令に広げる — GCC の出した Hello を動かす
tier: 300
source: 自作 (突き合わせる相手の CPU は YosysHQ の PicoRV32、ISC ライセンス。picorv32.v はこのリポジトリに置かない。枠と uart_tx は 11-13・7-1 の物)
board: —
device: SIM
---

# 11-15 自作の RV32I を 8 命令に広げる — GCC の出した Hello を動かす

この題は PC の Verilator と iverilog だけで動かす。組まない題なので、実体配線図と Analog Discovery 3 は入れない。
オシロの代わりに、シミュレーションの波形をロジックアナライザの画面の形に描く。

11-14 の 4 命令の CPU は、アセンブラで書いた Hello は動かせたが、11-13 で GCC が出した Hello は最初の `lui` で止まった。
GCC の Hello に出てくる命令は 7 種類 (LUI・ADDI・LBU・SW・BNE・JAL・JALR) だった。4 命令の CPU に無いのは **LUI・JAL・JALR・BNE** の 4 つである。
この題ではこの 4 つを足して 8 命令にし、`13-hello.hex` を **1 ビットも替えずに** 走らせる。
確かめ方は 11-14 と同じで、PicoRV32 と 1 命令ごとの記録を突き合わせる。最後に、8 命令では動かない C の例で限りを見る。

## 決めたこと

| 項目 | 決め | 理由 |
| --- | --- | --- |
| 足す命令 | LUI・JAL・JALR・BNE | GCC の Hello (`-Os`) に出てくる 7 種類のうち、11-14 に無い物。BEQ は GCC の Hello には出ないが、11-14 のプログラムのために残す |
| 作り | 11-14 の `rv_cpu` に書き足す。状態は増やさない | 4 つとも「実行」の 1 クロックで終わる。メモリの読み書きは無い |
| クロック | 足した 4 つは 3 クロック | 取り出しの 2 と実行の 1。ADDI と同じ |
| JALR の飛び先 | レジスタ + 即値の最下位のビットを 0 にする | RV32I の決まり |
| 飛び先が 4 の倍数でないとき | 何もしない (確かめていない) | 枠が番地の下 2 ビットを見ないので、同じ語を取り出す。PicoRV32 は既定で止まる。GCC の出力と乱数のプログラムには出ない |
| 枠・試験台・Hello | 11-13 のまま | CPU だけを替える題 |

## 足した命令の形

| 命令 | 31〜25 | 24〜20 | 19〜15 | 14〜12 | 11〜7 | 6〜0 | 働き |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `lui rd, imm` | imm[31:25] | imm[24:20] | imm[19:15] | imm[14:12] | rd | 0110111 | rd ← imm (下の 12 ビットは 0) |
| `jal rd, 先` | imm[20]・imm[10:5] | imm[4:1]・imm[11] | imm[19:15] | imm[14:12] | rd | 1101111 | rd ← PC + 4、PC ← PC + imm |
| `jalr rd, imm(rs1)` | imm[11:5] | imm[4:0] | rs1 | 000 | rd | 1100111 | rd ← PC + 4、PC ← (rs1 + imm) の最下位を 0 にした値 |
| `bne rs1, rs2, 先` | imm[12]・imm[10:5] | rs2 | rs1 | 001 | imm[4:1]・imm[11] | 1100011 | rs1 ≠ rs2 なら PC ← PC + imm |

- LUI は 12 ビットの即値では届かない数や番地を作る。`lui sp, 0x1` で sp が 0x1000 (4 KB の RAM の終わり) になる。下の 12 ビットは ADDI で足す
- JAL と JALR は、飛ぶ前に**次の命令の番地** (PC + 4) を rd に書く。関数を呼ぶ `jal ra, main` と、戻る `jalr zero, 0(ra)` (`ret`) の組がこれで動く。rd を x0 にすれば、ただのジャンプになる
- BNE は BEQ の funct3 を 001 にしただけで、形は同じ

## Verilog

11-14 の `rv_cpu.v` から替えた所だけを示す (全文は `sim/15-rv8-cpu.v`。11-14 との違いは 30 行)。

命令の切り分けと即値:

```verilog
    wire is_bne  = (opcode == 7'b1100011) && (funct3 == 3'b001);   // ここから 4 つが足した命令
    wire is_lui  = (opcode == 7'b0110111);
    wire is_jal  = (opcode == 7'b1101111);
    wire is_jalr = (opcode == 7'b1100111) && (funct3 == 3'b000);
```

```verilog
    wire [31:0] imm_u = {ir[31:12], 12'd0};                                      // LUI (上の 20 ビット)
    wire [31:0] imm_j = {{11{ir[31]}}, ir[31], ir[19:12], ir[20], ir[30:21], 1'b0}; // JAL
```

次の PC と、レジスタに書く値:

```verilog
    wire [31:0] sum = a + (is_sw ? imm_s : imm_i);       // ADDI の結果。LBU と SW では番地、JALR では飛び先
    wire        take   = (is_beq && (a == b)) || (is_bne && (a != b));
    wire [31:0] pc_4   = pc + 32'd4;                     // 次の命令。JAL と JALR は、これを戻り先として rd に書く
    wire [31:0] pc_rel = pc + (is_jal ? imm_j : imm_b);  // PC からの差で飛ぶ先
    wire [31:0] pc_nxt = is_jalr ? {sum[31:1], 1'b0}     // JALR: レジスタ + 即値。最下位のビットは 0 にする
                       : (is_jal || take) ? pc_rel : pc_4;
    // 実行のクロックでレジスタに書く命令と、その値
    wire        wr_exec = is_addi || is_lui || is_jal || is_jalr;
    wire [31:0] wd_exec = is_addi ? sum : is_lui ? imm_u : pc_4;
```

実行の状態 (`S_EXEC`) の頭の 2 つの枝:

```verilog
                if (wr_exec) begin
                    if (rd != 5'd0) begin regs[rd] <= wd_exec; ret_rd <= rd; ret_wdata <= wd_exec; end
                    pc <= pc_nxt; state <= S_FETCH; ret_valid <= 1'b1;
                end else if (is_beq || is_bne) begin
```

- JALR の飛び先は、ADDI と同じ足し算器 `sum` (レジスタ + I 形の即値) を使い回す。足し算器は 3 つになった (`sum`・`pc_4`・`pc_rel`)。11-14 は 2 つ
- 11-14 では「PC + 4 か PC + 即値」を 1 つの足し算器で作った。JAL と JALR は PC + 4 を rd に書きながら別の所へ飛ぶので、PC + 4 を別に持つ
- レジスタに書く値は `wd_exec` の 3 択 (足し算の結果・LUI の即値・戻り先)。書く所は 1 か所のまま

## プログラム

主役は 11-13 の `13-hello.hex` で、GCC の出力をそのまま使う。ほかに 2 本を足した。

- `sim/15-ops.S` (236 バイト): 足した 4 命令を 1 つずつ試す。BNE の飛ぶ・飛ばない、LUI の置く 20 ビット、LUI と ADDI で作る 32 ビットの数、JAL の戻り先、
  JALR の戻り先と最下位のビット、関数の呼び出しと戻りの 6 つを試し、通るたびに `A`〜`F` を出す
- `sim/15-two.c`: 下の C。`put` を関数のまま 2 回呼ぶ

```c
/* two.c  put を 2 回呼ぶ (11-15)。main が戻り先 (ra) をスタックにしまって読み戻すので、8 命令に無い LW が出る */
#define UART_TX (*(volatile unsigned int *)0xFFFFFFF8u)

__attribute__((noinline)) static void put(const char *s)
{
    while (*s)
        UART_TX = *s++;
}

int main(void)
{
    put("Hello, ");
    put("RISC-V!\n");
    return 0;
}
```

乱数のプログラムは 11-14 の `14-rv-rand.py` を `--isa rv8` で使う。LUI・JAL・JALR・BNE を混ぜる。JAL と分岐は先の番地へだけ飛ぶ。
JALR は、飛び先の番地を直前の ADDI で作ってから飛ぶ (2 回に 1 回は最下位のビットを 1 にしておく)。

## 動かす

```bash
# WSL2 の bash
cd 06-fpga/11-cpu/sim
PICORV32=<取ってきた所>/picorv32/picorv32.v sh 15-rv8-run.sh
```

```text
ops: 236 バイト。命令の種類: addi 22  bne 10  jal 9  jalr 2  lbu 3  lui 2  sw 11
15-ops.hex と同じ
two: 101 バイト。命令の種類: addi 7  bne 1  jal 5  jalr 2  lbu 1  lui 1  lw 1  sw 3
15-two.hex と同じ
lint rv_frame + rv_cpu (8 命令): 0 warnings
== 13-hello.hex (自作の 8 命令)
UART: "Hello, RISC-V!\n" (15 字、フレーミングの誤り 0)
命令 68 個: ADDI 19 LBU 15 SW 16 BEQ 0 BNE 15 LUI 1 JAL 1 JALR 1 ほか 0
最初のスタートビット: 29 クロックめ。UART を待ったのは 32564 クロック
halt: exit_code = 0、68 命令、32830 クロック (待ちを除くと 266)、trap = 0、bad_addr = 0
== 13-hello.hex (PicoRV32)
halt: exit_code = 0、68 命令、32852 クロック (待ちを除くと 414)、trap = 0、bad_addr = 0
Verilator と iverilog で同じ
PicoRV32 と、命令の記録 69 行・読み書きの記録 31 行が同じ
== 14-hello.hex (自作の 8 命令)
UART: "Hello, RISC-V!\n" (15 字、フレーミングの誤り 0)
命令 79 個: ADDI 16 LBU 16 SW 16 BEQ 31 BNE 0 LUI 0 JAL 0 JALR 0 ほか 0
最初のスタートビット: 17 クロックめ。UART を待ったのは 32522 クロック
halt: exit_code = 0、79 命令、32823 クロック (待ちを除くと 301)、trap = 0、bad_addr = 0
== 14-hello.hex (PicoRV32)
halt: exit_code = 0、79 命令、32846 クロック (待ちを除くと 464)、trap = 0、bad_addr = 0
Verilator と iverilog で同じ
PicoRV32 と、命令の記録 80 行・読み書きの記録 32 行が同じ
== 14-ops.hex (自作の 8 命令)
UART: "ABCDEFGH\n" (9 字、フレーミングの誤り 0)
命令 63 個: ADDI 29 LBU 7 SW 11 BEQ 16 BNE 0 LUI 0 JAL 0 JALR 0 ほか 0
最初のスタートビット: 18 クロックめ。UART を待ったのは 18533 クロック
halt: exit_code = 0、63 命令、18758 クロック (待ちを除くと 225)、trap = 0、bad_addr = 0
== 14-ops.hex (PicoRV32)
halt: exit_code = 0、63 命令、18773 クロック (待ちを除くと 349)、trap = 0、bad_addr = 0
Verilator と iverilog で同じ
PicoRV32 と、命令の記録 64 行・読み書きの記録 18 行が同じ
== 15-ops.hex (自作の 8 命令)
UART: "ABCDEF\n" (7 字、フレーミングの誤り 0)
命令 49 個: ADDI 20 LBU 3 SW 9 BEQ 0 BNE 10 LUI 2 JAL 3 JALR 2 ほか 0
最初のスタートビット: 18 クロックめ。UART を待ったのは 13903 クロック
halt: exit_code = 0、49 命令、14074 クロック (待ちを除くと 171)、trap = 0、bad_addr = 0
== 15-ops.hex (PicoRV32)
halt: exit_code = 0、49 命令、14089 クロック (待ちを除くと 245)、trap = 0、bad_addr = 0
Verilator と iverilog で同じ
PicoRV32 と、命令の記録 50 行・読み書きの記録 12 行が同じ
== 15-two.hex (自作の 8 命令)
UART: "Hello, RISC-V!\n" (15 字、フレーミングの誤り 0)
trap: 実行できない命令で止まった。91 命令、32845 クロック、pc = 00000044
== 15-two.hex (PicoRV32)
UART: "Hello, RISC-V!\n" (15 字、フレーミングの誤り 0)
halt: exit_code = 0、95 命令、32899 クロック (待ちを除くと 543)、trap = 0、bad_addr = 0
乱数のプログラム 200 本 (実行した命令は合わせて 28503 個) で、PicoRV32 と違ったのは 0 本
== yosys 0.33 synth_gowin rv_cpu (8 命令)
ALU 93  DFF 4  DFFR 10  DFFRE 96  LUT1 1363  LUT2 136  LUT3 98  LUT4 359  MUX2_LUT5 844  MUX2_LUT6 417  MUX2_LUT7 208  MUX2_LUT8 103  RAM16SDP4 32
== Yosys 0.70+16 synth_gowin rv_cpu (8 命令)
ALU 93  DFF 4  DFFR 10  DFFRE 96  LUT1 100  LUT2 37  LUT3 180  LUT4 169  MUX2_LUT5 111  MUX2_LUT6 28  MUX2_LUT7 10  MUX2_LUT8 4  RAM16SDP4 32
PASS (全部)
```

11-14 の 2 本 (`14-hello.hex`・`14-ops.hex`) も、8 命令の CPU で 11-14 と同じクロック数で動く。足した命令が前の 4 つを壊していない。

## シミュレーションの波形

GCC の Hello の初めを、100 ns から 1 µs (マイクロ秒) ぶん描いた。クロックの数え方と時刻は 11-13 と同じ (n クロックめが n × 37.037 ns)。PC は下の 6 ビットだけ出した。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/logic/15-rv8-gcc-hello.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図1 jal で main (0x14) へ飛び、19 クロック後に TXD が下がる
device: generic
time: 100ns/div
start: 100ns
signals:
  CLK: clock 27MHz
  S1: edges 100ns=0 666.667ns=1 740.741ns=0 962.963ns=1 1037.037ns=0
  S0: edges 100ns=1 111.111ns=0 185.185ns=1 222.222ns=0 296.296ns=1 333.333ns=0 407.407ns=1 444.444ns=0 518.519ns=1 555.556ns=0 629.63ns=1 666.667ns=0 814.815ns=1 851.852ns=0 925.926ns=1 962.963ns=0
  VALID: edges 100ns=0 111.111ns=1 185.185ns=0 222.222ns=1 296.296ns=0 333.333ns=1 407.407ns=0 444.444ns=1 518.519ns=0 555.556ns=1 629.63ns=0 666.667ns=1 814.815ns=0 851.852ns=1 925.926ns=0 962.963ns=1
  READY: edges 100ns=0 148.148ns=1 185.185ns=0 259.259ns=1 296.296ns=0 370.37ns=1 407.407ns=0 481.481ns=1 518.519ns=0 592.593ns=1 629.63ns=0 703.704ns=1 740.741ns=0 777.778ns=1 814.815ns=0 888.889ns=1 925.926ns=0 1000ns=1 1037.037ns=0 1074.074ns=1
  WR: edges 100ns=0 962.963ns=1 1037.037ns=0
  PC5: edges 100ns=0 740.741ns=1
  PC4: edges 100ns=0 333.333ns=1 740.741ns=0
  PC3: edges 100ns=0 222.222ns=1 333.333ns=0 444.444ns=1 740.741ns=0 1037.037ns=1
  PC2: edges 100ns=0 111.111ns=1 222.222ns=0 333.333ns=1 444.444ns=0 555.556ns=1 740.741ns=0 851.852ns=1 1037.037ns=0
  PC1: low
  PC0: low
  TXD: edges 100ns=1 1037.037ns=0
buses:
  STATE: S1 S0 dec
  PC: PC5..PC0 hex
cursors: [333.333ns, 1037.037ns]
```

</details>

- PC は 0x00 (`lui`)・0x04 (`addi`)・0x08 (`jal`) と 3 クロックずつ進み、X1 (9 クロックめ) で 0x14 へ飛ぶ。`jal ra, main` が実行され、ra に 0x0C が入った
- 0x14・0x18 の `li` (ADDI) が 3 クロックずつ、0x1C の `lbu` が 5 クロック (STATE = 2 が 2 クロック)、0x20 の `addi` が 3 クロック
- 0x24 の `sw` が 26 クロックめに UART へ書き始め (WR = 1)、X2 (28 クロックめ) で TXD が下がる。ΔX (Δ はデルタ) = 703.7 ns = 19 クロック
- PicoRV32 は同じ所まで 42 クロックかかった (11-13 の図2)

## 見るべき値 (シミュレーションを実行して得た値)

GCC の Hello (`13-hello.hex`) を 3 つの CPU で走らせた。

| 項目 | PicoRV32 (11-13) | 自作の 4 命令 (11-14) | 自作の 8 命令 | 分かること |
| --- | --- | --- | --- | --- |
| UART に出た字 | `Hello, RISC-V!` と改行 | 出ない (`lui` で `trap`) | `Hello, RISC-V!` と改行 | 4 つ足して GCC の出力が動いた |
| 実行した命令 | 68 個 | 1 個 | 68 個 | ADDI 19・SW 16・LBU 15・BNE 15・LUI 1・JAL 1・JALR 1 |
| 命令の記録 | (相手) | — | 69 行が一致 | 番地・機械語・書いたレジスタと値が同じ |
| 待ちを除いたクロック | 414 | — | 266 | 自作は 0.64 倍。266 = 3 × 37 + 5 × 31 |
| 1 命令あたり | 6.1 クロック | — | 3.9 クロック | LBU と SW が 5、ほかは 3 |
| 止まるまで | 32 852 クロック | — | 32 830 クロック | 差は 22 クロック。UART の待ちが 99 % |
| 最初のスタートビット | 42 クロックめ | — | 28 クロックめ (図1 の X2) | 試験台は次のクロックで気づくので 29 と出す |

| 確かめ | 結果 |
| --- | --- |
| 足した命令の試し (`15-ops.hex`) | `ABCDEF` と改行。49 命令、PicoRV32 と記録が一致 |
| 11-14 の 2 本 | 11-14 と同じ出力・同じクロック数。PicoRV32 と記録が一致 |
| 乱数のプログラム (8 命令) | 200 本・28 503 命令で、PicoRV32 と違ったのは 0 本 |

突き合わせが効いているかは、11-14 と同じくわざと壊して確かめた (書き替えた版は置き場に残していない)。

| 壊し方 | 乱数の 200 本 | 足した命令の試し |
| --- | --- | --- |
| JALR の飛び先の最下位のビットを 0 にしない | 197 本が違う | `ABCD!` で止まる |
| BNE を「等しければ飛ぶ」にする | 200 本が違う | `!` で止まる |

## 8 命令の限り

`15-two.c` を GCC に通すと、命令が 8 種類出る。7 種類に **LW** が加わる。

- `main` は `put` を呼ぶ前に、自分の戻り先 (ra) をスタックにしまう (`sw ra,12(sp)`)。`put` を呼ぶと ra が書き替わるからである。戻る前に `lw ra,12(sp)` で読み戻す
- 8 命令の CPU は、2 つの文字列を出し終えた後の 0x44 番地の `lw` で止まる (91 命令、`trap`)。PicoRV32 は 95 命令で `halt` まで進む
- **関数から関数を呼ぶ C は、LW が無いと戻れない**。11-13 の Hello が動いたのは、GCC が `put` を `main` に埋め込み、呼び出しが 1 段になったから
- レジスタどうしの足し算 (ADD) も無い。`a + b` を書いた C は動かない。8 命令で書ける C は、数を 1 ずつ進めて読み書きするループまでである

LW・ADD・SUB・シフト・大小の比較と足していけば、RV32I の全部になる。それが PicoRV32 で、この先の 11-16 と 11-17 は PicoRV32 を使う。
自作の CPU を広げるなら、やり方はこの題と同じである。GCC の出力から足りない命令を拾い、足して、PicoRV32 と突き合わせる。

## FPGA に載せるとき

`rv_cpu` だけを yosys の `synth_gowin` で合成した (枠の RAM は入れない)。

| 回路 | Yosys 0.70+16 (OSS CAD Suite) | yosys 0.33 (`/usr/bin/yosys`) |
| --- | --- | --- |
| 自作の 4 命令 (11-14) | LUT 359、MUX2 109、ALU 63、DFF 109、RAM16SDP4 32 | LUT 654、MUX2 261、ALU 63、DFF 109、RAM16SDP4 32 |
| 自作の 8 命令 | LUT 486、MUX2 153、ALU 93、DFF 110、RAM16SDP4 32 | LUT 1956、MUX2 1572、ALU 93、DFF 110、RAM16SDP4 32 |
| PicoRV32 (11-14 で数えた) | LUT 1351、MUX2 285、ALU 352、DFF 573、RAM16SDP4 32 | LUT 1747、MUX2 406、ALU 424、DFF 573、RAM16SDP4 32 |

- ALU は 63 から 93 に増えた。足し算器が 1 つ増えたぶん (30 個)
- 4 命令を足して、LUT は 359 から 486 に増えた (Yosys 0.70+16)。PicoRV32 の 3 分の 1 ほど
- yosys 0.33 では LUT と MUX2 が 3 倍以上に増えた。レジスタに書く値の 3 択の作り方が版で違うためと見ているが、原因は確かめていない。数は道具の版で大きく変わる (8-18)
- 配置配線はしていない

## シミュレーションでの確かめ

xPack GNU RISC-V Embedded GCC 15.2.0・Python 3.12・Verilator 5.042・iverilog 12・yosys 0.33・Yosys 0.70+16 で `sim/15-rv8-run.sh` を走らせた。
PicoRV32 は YosysHQ/picorv32 の `ef203c2`。置き場は `sim/15-rv8-cpu.v` `sim/15-ops.S` `sim/15-ops.hex` `sim/15-two.c` `sim/15-two.hex`
(枠・試験台・Hello は `sim/13-rv-frame.v` `sim/13-rv-tb.v` `sim/13-hello.hex`、乱数は `sim/14-rv-rand.py`)。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`、枠と CPU) | 警告 0 件 | 0 件 | 合った |
| 11-14 との違い | 30 行 | `diff` で 30 行 | 合った |
| GCC の Hello | 15 字、68 命令、32 830 クロック、待ちを除くと 266 | 同じ (Verilator・iverilog) | 合った |
| PicoRV32 との突き合わせ | 記録が一致 | 4 本とも一致 (69・80・64・50 行) | 合った |
| 足した命令の試し | `ABCDEF` と改行、49 命令 | 同じ | 合った |
| 乱数のプログラム | 200 本とも一致 | 違ったのは 0 本 (28 503 命令) | 合った |
| わざと壊した 2 つの版 | 見つかる | 197 本と 200 本が違う。試しは `ABCD!` と `!` | 合った |
| `15-two.hex` | 8 命令は 0x44 の `lw` で `trap`、PicoRV32 は `halt` | 91 命令で `trap` (pc = 0x44)、95 命令で `halt` | 合った |
| 図1 | 9・26・28 クロックめ | VCD をクロックごとの表にして読んだ値 | 合った |
| 合成 | 上の表 | 「動かす」の出力のとおり (LUT と MUX2 は種類ごとの数を足した) | 合った |

配置配線と実機での確かめはしていない (SIM の題)。飛び先が 4 の倍数でない場合の動きは確かめていない。

## 出典

- 自作。命令の形 (LUI・JAL・JALR・BNE) と、JALR が最下位のビットを 0 にする決まりは
  [The RISC-V Instruction Set Manual](https://github.com/riscv/riscv-isa-manual) Volume I の RV32I の章
- 戻り先を ra に入れ、呼ぶ側がスタックにしまう決まりは [RISC-V ELF psABI](https://github.com/riscv-non-isa/riscv-elf-psabi-doc) の呼び出し規約
- 突き合わせの相手は [PicoRV32](https://github.com/YosysHQ/picorv32) (YosysHQ、ISC ライセンス)

参考: [RISC-V (Wikipedia)](https://ja.wikipedia.org/wiki/RISC-V)
