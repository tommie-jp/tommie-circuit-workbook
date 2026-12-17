# 11-17 のおまけ: 総和に、引き算・比較・シフト・バイト読み書き・関数呼び出しを混ぜた物
    .globl _start
_start:
    li    sp, 0x1000
    li    s0, 0x400
    li    s1, 0x800
    li    t0, 0x12345678
    li    a0, 0
    mv    t1, s0
1:  slli  t2, t0, 13
    xor   t0, t0, t2
    srli  t2, t0, 17
    xor   t0, t0, t2
    slli  t2, t0, 5
    xor   t0, t0, t2
    sw    t0, 0(t1)
    addi  t1, t1, 4
    bltu  t1, s1, 1b
    mv    s2, s0
2:  lw    a1, 0(s2)
    jal   ra, step
    addi  s2, s2, 4
    blt   s2, s1, 2b
    sw    a0, -4(zero)
3:  j     3b
step:
    addi  sp, sp, -8
    sw    ra, 4(sp)
    sb    a1, 0(sp)         # バイトで書いて、半語で読む
    srli  t2, a1, 8
    sb    t2, 1(sp)
    lh    t3, 0(sp)
    sub   a0, a0, t3
    slli  t4, a0, 7         # 回転
    srli  t5, a0, 25
    or    a0, t4, t5
    add   a0, a0, a1
    slt   t6, a0, a1
    sltu  t4, a1, a0
    add   a0, a0, t6
    xor   a0, a0, t4
    andi  t2, a1, 31
    sra   t3, a1, t2
    add   a0, a0, t3
    bge   a1, zero, 4f
    auipc t2, 0
    add   a0, a0, t2
4:  lbu   t3, 1(sp)
    xor   a0, a0, t3
    lw    ra, 4(sp)
    addi  sp, sp, 8
    jalr  zero, 0(ra)
