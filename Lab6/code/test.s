.globl _start

.text

_start:

                                          # No Forward   Forwarding
    ADDI x1, x0, 0x12    # MOV R1, 0x12   0x12           0x12
    ADDI x1, x0, 0x13    # MOV R1, 0x13   0x13           0x13
    ADDI x1, x0, 0x14    # MOV R1, 0x14   0x14           0x14
    ADDI x1, x0, 0x15    # MOV R1, 0x15   0x15           0x15
    ADDI x1, x0, 0x16    # MOV R1, 0x16   0x16           0x16

    ADDI x2, x1, 0x00    # MOV R2, R1     0x13           0x16
    ADDI x3, x1, 0x00    # MOV R3, R1     0x14           0x16
    ADDI x4, x1, 0x00    # MOV R4, R1     0x15           0x16
    ADDI x5, x1, 0x00    # MOV R5, R1     0x16           0x16

    EBREAK    
.end


