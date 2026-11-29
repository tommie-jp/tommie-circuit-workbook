# ops.S  4 命令を 1 つずつ試す (11-14)。合っていれば A〜H と改行を UART に出して止まる。違えば ! を出して exit_code = 1
    .text
    .globl _start
_start:
    addi  s0, zero, 65          # 'A'。試しを 1 つ通るごとに 1 を足して出す
# A: ADDI の負の即値。5 + (-5) = 0
    addi  t0, zero, 5
    addi  t0, t0, -5
    beq   t0, zero, 1f
    beq   zero, zero, bad
1:  sw    s0, -8(zero)
    addi  s0, s0, 1
# B: 32 ビットで桁があふれて戻る。-1 + 1 = 0
    addi  t0, zero, -1          # 0xFFFFFFFF
    addi  t0, t0, 1
    beq   t0, zero, 1f
    beq   zero, zero, bad
1:  sw    s0, -8(zero)
    addi  s0, s0, 1
# C: x0 には書けない
    addi  zero, zero, 7
    addi  t0, zero, 0
    beq   t0, zero, 1f
    beq   zero, zero, bad
1:  sw    s0, -8(zero)
    addi  s0, s0, 1
# D: BEQ は等しくなければ飛ばない
    addi  t0, zero, 1
    beq   t0, zero, bad
    sw    s0, -8(zero)
    addi  s0, s0, 1
# E: LBU は 4 つのバイトを番地の順に読む (下の番地が下の桁)。0x11 0x22 0x33 0x44
    addi  t1, zero, %lo(dat)
    lbu   t0, 0(t1)
    addi  t0, t0, -0x11
    beq   t0, zero, 1f
    beq   zero, zero, bad
1:  lbu   t0, 1(t1)
    addi  t0, t0, -0x22
    beq   t0, zero, 1f
    beq   zero, zero, bad
1:  lbu   t0, 2(t1)
    addi  t0, t0, -0x33
    beq   t0, zero, 1f
    beq   zero, zero, bad
1:  lbu   t0, 3(t1)
    addi  t0, t0, -0x44
    beq   t0, zero, 1f
    beq   zero, zero, bad
1:  sw    s0, -8(zero)
    addi  s0, s0, 1
# F: LBU は符号を広げない。0xF0 は 240 (-16 ではない)
    lbu   t0, 4(t1)
    addi  t0, t0, -240
    beq   t0, zero, 1f
    beq   zero, zero, bad
1:  sw    s0, -8(zero)
    addi  s0, s0, 1
# G: SW で書いた語を LBU で読み戻す。-2 = 0xFFFFFFFE → 0xFE 0xFF 0xFF 0xFF
    addi  t0, zero, -2
    sw    t0, 8(t1)
    lbu   t2, 8(t1)
    addi  t2, t2, -254
    beq   t2, zero, 1f
    beq   zero, zero, bad
1:  lbu   t2, 11(t1)
    addi  t2, t2, -255
    beq   t2, zero, 1f
    beq   zero, zero, bad
1:  sw    s0, -8(zero)
    addi  s0, s0, 1
# H: 後ろへ飛ぶ BEQ で 3 回まわる
    addi  t0, zero, 3
2:  addi  t0, t0, -1
    beq   t0, zero, 1f
    beq   zero, zero, 2b
1:  sw    s0, -8(zero)
    addi  t0, zero, 10          # 改行
    sw    t0, -8(zero)
    sw    zero, -4(zero)        # 止まる合図。exit_code = 0
halt:
    beq   zero, zero, halt
bad:
    addi  t0, zero, 33          # '!'
    sw    t0, -8(zero)
    addi  t0, zero, 1
    sw    t0, -4(zero)          # exit_code = 1
    beq   zero, zero, halt
    .balign 4
dat:
    .byte 0x11, 0x22, 0x33, 0x44
    .byte 0xF0, 0, 0, 0
    .word 0
