# 11-17 のおまけ: メモリに 256 個の数を書き、読み戻して足す。答えを 0xFFFFFFFC に書いて止まる
    .globl _start
_start:
    li    s0, 0x400         # 配列の先頭
    li    s1, 0x800         # 配列の終わり
    li    t0, 0x12345678    # 種
    mv    t1, s0
1:  slli  t2, t0, 13        # xorshift32: 毎回ちがう数を作る
    xor   t0, t0, t2
    srli  t2, t0, 17
    xor   t0, t0, t2
    slli  t2, t0, 5
    xor   t0, t0, t2
    sw    t0, 0(t1)
    addi  t1, t1, 4
    bne   t1, s1, 1b
    li    a0, 0             # 総和
    mv    t1, s0
2:  lw    t2, 0(t1)
    add   a0, a0, t2
    addi  t1, t1, 4
    bne   t1, s1, 2b
    sw    a0, -4(zero)      # 答えを書いて終わり
3:  j     3b
