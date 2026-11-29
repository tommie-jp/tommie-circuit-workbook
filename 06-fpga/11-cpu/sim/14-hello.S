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
