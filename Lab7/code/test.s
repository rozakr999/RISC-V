.globl _start

.text

_start:
    ADDI x1, x0, 4
LOOP:
    ADDI x1, x1, -1
    BNE x1, x0, LOOP
    EBREAK
.end


