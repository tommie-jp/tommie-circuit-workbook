# ops.S  足した 4 命令 (LUI・JAL・JALR・BNE) を 1 つずつ試す (11-15)。合っていれば A〜F と改行を出して止まる。違えば ! と exit_code = 1
    .text
    .globl _start
_start:
    addi  s0, zero, 65          # 'A'
# A: BNE は違えば飛び、等しければ飛ばない
    addi  t0, zero, 1
    bne   t0, zero, 1f
    jal   zero, bad
1:  bne   t0, t0, bad
    sw    s0, -8(zero)
    addi  s0, s0, 1
# B: LUI は上の 20 ビットを置き、下の 12 ビットを 0 にする。0x12345000 の 4 バイトを SW と LBU で読む
    lui   t0, 0x12345
    sw    t0, 0x400(zero)
    lbu   t1, 0x400(zero)       # 0x00
    bne   t1, zero, bad
    lbu   t1, 0x401(zero)       # 0x50
    addi  t1, t1, -0x50
    bne   t1, zero, bad
    lbu   t1, 0x403(zero)       # 0x12
    addi  t1, t1, -0x12
    bne   t1, zero, bad
    sw    s0, -8(zero)
    addi  s0, s0, 1
# C: LUI と ADDI で 32 ビットの数を作る。0xFFFFF000 + 0x7FF + 0x7FF + 2 = 0
    lui   t0, 0xFFFFF
    addi  t0, t0, 0x7FF
    addi  t0, t0, 0x7FF
    addi  t0, t0, 2
    bne   t0, zero, bad
    sw    s0, -8(zero)
    addi  s0, s0, 1
# D: JAL は次の命令の番地を rd に書いて飛ぶ
    jal   t0, 1f
here:
    jal   zero, bad
1:  addi  t1, zero, %lo(here)
    bne   t0, t1, bad
    sw    s0, -8(zero)
    addi  s0, s0, 1
# E: JALR はレジスタ + 即値へ飛び、次の命令の番地を rd に書く。飛び先の最下位のビットは捨てる
    addi  t2, zero, %lo(land)
    addi  t2, t2, -7            # land - 7。即値の 8 を足すと land + 1
    jalr  t0, 8(t2)
back:
    jal   zero, bad
land:
    addi  t1, zero, %lo(back)
    bne   t0, t1, bad
    jal   t0, 1f                # 捨てていなければ PC が奇数のままで、ここの戻り先も奇数になる
after:
    jal   zero, bad
1:  addi  t1, zero, %lo(after)
    bne   t0, t1, bad
    sw    s0, -8(zero)
    addi  s0, s0, 1
# F: 関数を呼んで戻る (JAL で呼び、JALR で戻る)
    jal   ra, func
    addi  a0, a0, -42
    bne   a0, zero, bad
    sw    s0, -8(zero)
    addi  t0, zero, 10          # 改行
    sw    t0, -8(zero)
    sw    zero, -4(zero)        # 止まる合図。exit_code = 0
halt:
    jal   zero, halt
func:
    addi  a0, zero, 42
    jalr  zero, 0(ra)
bad:
    addi  t0, zero, 33          # '!'
    sw    t0, -8(zero)
    addi  t0, zero, 1
    sw    t0, -4(zero)          # exit_code = 1
    jal   zero, halt
