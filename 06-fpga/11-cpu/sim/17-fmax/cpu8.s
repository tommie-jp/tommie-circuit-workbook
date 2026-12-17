start:  LDI 0x5A
        ST x
        LDI 0
        ST s
        LDI 1
        ST k
        LDI 0x1D
        ST m
loop:   LD x
        SHL
        JNC sk
        XOR m
sk:     ST x
        ADD s
        ST s
        OUT
        SUB x
        AND x
        OR k
        XOR s
        SHR
        ADDI 0x37
        ST k
        SUBI 1
        JNZ loop
        LDI 3
        ST s
        JMP loop
        .org 0xF0
x:      .db 0
s:      .db 0
k:      .db 0
m:      .db 0
