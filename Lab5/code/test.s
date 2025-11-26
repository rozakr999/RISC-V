.globl _start

.text

_start:

    LI      x4, 0x12
    NOP
    NOP
    NOP

    LI      x5, 0x34
    NOP
    NOP
    NOP

    ORI     x6, x5, 0x88
    NOP
    NOP
    NOP

    SUB     x7, x5, x4
    NOP
    NOP
    NOP

    ADD     x8, x5, x4
    NOP
    NOP
    NOP

    EBREAK    
.end

