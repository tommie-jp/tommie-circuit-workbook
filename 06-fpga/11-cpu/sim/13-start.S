# start.S  リセットで最初に動く所 (11-13)。スタックの底を決めて main を呼び、戻り値を止まる合図に書く
    .section .text.start
    .globl _start
_start:
    lui   sp, %hi(_stack_top)
    addi  sp, sp, %lo(_stack_top)
    jal   ra, main
    sw    a0, -4(zero)          # 0xFFFFFFFC: 止まる合図
1:  jal   zero, 1b              # ここで回り続ける
