# ADDI・LBU・SW・BEQ だけ (11-14 の 4 命令の CPU でも動く)
 .globl _start
_start: addi x5,x0,-1
 addi x6,x0,1365
 addi x9,x0,0
l: addi x10,x0,-1
 addi x10,x10,1          # 32 桁を全部伝わる桁上げ
 sw x10,0x408(x0)
 beq x10,x0,1f
 addi x9,x9,77
1: addi x5,x5,2047
 addi x6,x6,-1365
 sw x5,0x400(x0)
 lbu x7,0x401(x0)
 lbu x8,0x400(x0)
 beq x7,x8,2f
 addi x9,x9,1
2: sw x9,0x404(x0)
 sw x6,0x40c(x0)
 lbu x11,0x40f(x0)
 addi x11,x11,-255
 sw x11,0x410(x0)
 beq x11,x0,3f
 addi x9,x9,-2048
3: beq x0,x0,l
