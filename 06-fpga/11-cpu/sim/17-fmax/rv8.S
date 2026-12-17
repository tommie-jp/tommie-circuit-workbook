# 上の 4 命令に LUI・BNE・JAL・JALR を足した物 (11-15 の 8 命令の CPU 用)
 .globl _start
_start: addi x5,x0,-1
 addi x9,x0,0
 lui x6,0xABCDE
l: lui x10,0xFFFFF
 addi x10,x10,2047
 addi x10,x10,2047
 addi x10,x10,2
 bne x10,x0,9f
 addi x5,x5,2047
 addi x6,x6,-1365
 sw x5,0x400(x0)
 sw x6,0x404(x0)
 jal x1,f
 lbu x7,0x401(x0)
 lbu x8,0x405(x0)
 bne x7,x8,2f
 addi x9,x9,1
2: sw x9,0x408(x0)
 jal x0,l
9: sw x10,0x40c(x0)
 jal x0,l
f: addi x9,x9,3
 sw x1,0x410(x0)
 jalr x0,0(x1)
